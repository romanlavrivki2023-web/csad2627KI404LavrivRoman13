"""Рендер осцилограм з VCD (GHDL) у стилі GTKWave."""
import sys, os
NO_TITLE = os.environ.get("NO_TITLE") == "1"
from vcdvcd import VCDVCD
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

VCD = sys.argv[1] if len(sys.argv) > 1 else "tb_uart.vcd"
OUT = sys.argv[2] if len(sys.argv) > 2 else "../img"
v = VCDVCD(VCD)
FS = 1e-15  # timescale = 1 fs

BG, GRID, WAVE, BUS, TXT, MARK = "#fdf6e3", "#e4dcc3", "#268bd2", "#b58900", "#586e75", "#dc322f"
ANN = "#6c71c4"


def tv(name):
    return [(t * FS * 1e6, val) for t, val in v[name].tv]  # мікросекунди


def at(name, t_us):
    last = None
    for t, val in tv(name):
        if t > t_us:
            break
        last = val
    return last


def to_hex(val, width=8):
    if val is None or any(c in val for c in "xXuUzZ"):
        return "X"
    return f"{int(val, 2):0{(width + 3) // 4}X}"


def plot(signals, t0, t1, fname, title, markers=(), annotate_bits=None):
    n = len(signals)
    fig, ax = plt.subplots(figsize=(14.5, 0.58 * n + 1.3), dpi=130)
    fig.patch.set_facecolor(BG)
    ax.set_facecolor(BG)
    for i, (label, name, kind) in enumerate(signals):
        y = n - 1 - i
        pts = [(t, val) for t, val in tv(name) if t <= t1]
        start = at(name, t0)
        seg = [(t0, start)] + [(t, val) for t, val in pts if t0 < t <= t1]
        seg.append((t1, seg[-1][1]))
        if kind == "bit":
            xs, ys = [], []
            for (ta, va), (tb, _) in zip(seg[:-1], seg[1:]):
                lvl = 0.75 if va == "1" else (0.05 if va == "0" else 0.4)
                xs += [ta, tb]
                ys += [y + lvl, y + lvl]
            ax.plot(xs, ys, color=WAVE, lw=1.7, solid_capstyle="round")
        else:  # шина
            w = 8 if kind == "bus8" else 32
            for (ta, va), (tb, _) in zip(seg[:-1], seg[1:]):
                if tb <= ta:
                    continue
                d = min((tb - ta) * 0.15, (t1 - t0) * 0.004)
                xs = [ta, ta + d, tb - d, tb, tb - d, ta + d, ta]
                ys = [y + .4, y + .75, y + .75, y + .4, y + .05, y + .05, y + .4]
                ax.fill(xs, ys, color="#eee8d5", lw=0)
                ax.plot(xs, ys, color=BUS, lw=1.2)
                if (tb - ta) > (t1 - t0) * 0.025:
                    txt = to_hex(va, 8) if kind == "bus8" else (str(int(va, 2)) if va and set(va) <= set("01") else "X")
                    ax.text((ta + tb) / 2, y + .4, txt, color=TXT, fontsize=8 if len(txt) < 3 or (tb-ta) > (t1-t0)*0.05 else 6,
                            ha="center", va="center", family="monospace")
        ax.text(t0 - (t1 - t0) * 0.005, y + .4, label, color=TXT, fontsize=9,
                ha="right", va="center", family="monospace")
        ax.axhline(y - 0.12, color=GRID, lw=0.6)
    for (tm, lab, col) in markers:
        ax.axvline(tm, color=col, lw=1.0, ls="--", alpha=0.8)
        ax.text(tm, n + 0.05, lab, color=col, fontsize=8, ha="center", va="bottom")
    if annotate_bits:
        y_row, bits = annotate_bits
        for (tc, lab) in bits:
            ax.text(tc, n - 1 - y_row + 0.4, lab, color=ANN, fontsize=8, ha="center", va="center")
    ax.set_xlim(t0, t1)
    ax.set_ylim(-0.3, n + 0.5)
    ax.set_yticks([])
    ax.tick_params(colors=TXT, labelsize=8)
    for s in ax.spines.values():
        s.set_color(GRID)
    ax.set_xlabel("час (мкс)", color=TXT, fontsize=9)
    ax.grid(axis="x", color=GRID, lw=0.8)
    if not NO_TITLE:
        ax.set_title(title, color=TXT, fontsize=11, loc="left")
    plt.subplots_adjust(left=0.13, right=0.99, top=0.97 if NO_TITLE else 0.9, bottom=0.12 if n > 6 else 0.2)
    fig.savefig(f"{OUT}/{fname}", facecolor=BG)
    plt.close(fig)
    print("saved", fname)


def rising(name):
    out, prev = [], None
    for t, val in tv(name):
        if prev == "0" and val == "1":
            out.append(t)
        prev = val
    return out


starts = rising("tb_uart.tx_start")
rx_valids = rising("tb_uart.rx_valid")
ferrs = rising("tb_uart.rx_frame_err")
t_end = tv("tb_uart.sim_done")[-1][0]
T_TICK = next(t for t in rising("tb_uart.dut.os_tick") if t > 60.0)
BIT = 32.0  # мкс, період біта DUT (50*16*40 нс)

# 1. Огляд усієї симуляції
plot([("tb · rst", "tb_uart.rst", "bit"), ("tb · tx_start", "tb_uart.tx_start", "bit"),
      ("tb · tx_data", "tb_uart.tx_data[7:0]", "bus8"), ("dut · txd", "tb_uart.txd", "bit"),
      ("tb · ext_line", "tb_uart.ext_line", "bit"), ("dut · rxd", "tb_uart.rxd", "bit"),
      ("dut · rx_valid", "tb_uart.rx_valid", "bit"), ("dut · rx_data", "tb_uart.rx_data[7:0]", "bus8"),
      ("dut · rx_frame_err", "tb_uart.rx_frame_err", "bit")],
     0, t_end, "01_overview.png",
     "Рис. 1. Загальний вигляд симуляції: ТЕСТ 1 (Tx, петля) | ТЕСТ 2 (Rx від зовн. пристрою) | ТЕСТ 3 (помилка кадру)")

# 2. Тактовий сигнал і дільник частоти
plot([("dut · clk", "tb_uart.clk", "bit"), ("u_baud · cnt", "tb_uart.dut.u_baud.cnt", "int"),
      ("u_baud · os_tick", "tb_uart.dut.os_tick", "bit"), ("u_tx · tick_cnt", "tb_uart.dut.u_tx.tick_cnt", "int")],
     T_TICK - 2.2, T_TICK + 2.2, "02_clk_divider.png",
     "Рис. 2. CLK 25 МГц і дільник частоти: os_tick кожні 50 тактів (2 мкс) = 31250x16 Гц")

# 3. Передача байта 0xB9 (кадр 2 тесту 1)
t0 = starts[1]
bits = [(t0 + BIT * 0.5, "START")] + [(t0 + BIT * (i + 1.5), f"D{i}={(0xB9 >> i) & 1}") for i in range(8)] + [(t0 + BIT * 9.5, "STOP")]
plot([("tb · tx_start", "tb_uart.tx_start", "bit"), ("dut · txd", "tb_uart.txd", "bit"),
      ("u_tx · shreg", "tb_uart.dut.u_tx.shreg[7:0]", "bus8"), ("u_tx · bit_idx", "tb_uart.dut.u_tx.bit_idx", "int"),
      ("dut · tx_busy", "tb_uart.tx_busy", "bit"), ("dut · tx_done", "tb_uart.tx_done", "bit"),
      ("dut · rx_valid", "tb_uart.rx_valid", "bit"), ("dut · rx_data", "tb_uart.rx_data[7:0]", "bus8")],
     t0 - BIT * 0.3, t0 + BIT * 10.4, "03_tx_frame_B9.png",
     "Рис. 3. Передача байта 0xB9 = 1011_1001b (LSB first): старт '0', D0..D7 = 1,0,0,1,1,1,0,1, стоп '1'",
     markers=[(t0, "tx_start", MARK)], annotate_bits=(1, bits))

# 4. Прийом байта 0x8A від зовнішнього пристрою (тест 2, кадр 2)
ext_falls = []
prev = None
for t, val in tv("tb_uart.ext_line"):
    if prev == "1" and val == "0":
        ext_falls.append(t)
    prev = val
BE = 31.75
frames = []
for t in ext_falls:  # лише спади, що є початком кадру
    if not frames or t - frames[-1] > BE * 9.5:
        frames.append(t)
t0 = frames[1]
samples = [t for t, val in tv("tb_uart.dut.u_rx.tick_cnt")
           if t0 < t < t0 + BE * 10 and val and int(val, 2) == 0]
bits = [(t0 + BE * 0.5, "START")] + [(t0 + BE * (i + 1.5), f"D{i}={(0x8A >> i) & 1}") for i in range(8)] + [(t0 + BE * 9.5, "STOP")]
plot([("tb · ext_line", "tb_uart.ext_line", "bit"), ("u_rx · rx_meta", "tb_uart.dut.u_rx.rx_meta", "bit"),
      ("u_rx · rx_sync", "tb_uart.dut.u_rx.rx_sync", "bit"), ("u_rx · shreg", "tb_uart.dut.u_rx.shreg[7:0]", "bus8"),
      ("u_rx · bit_idx", "tb_uart.dut.u_rx.bit_idx", "int"), ("dut · rx_valid", "tb_uart.rx_valid", "bit"),
      ("dut · rx_data", "tb_uart.rx_data[7:0]", "bus8")],
     t0 - BE * 0.3, t0 + BE * 10.4, "04_rx_frame_8A.png",
     "Рис. 4. Прийом 0x8A від зовнішнього пристрою (31,75 мкс/біт): червоні лінії — моменти вибірки в середині біта",
     markers=[(s, "", MARK) for s in samples], annotate_bits=(0, bits))  # підписи бітів на rxd

# 5. Помилка кадру
t0 = frames[-1]
plot([("tb · ext_line", "tb_uart.ext_line", "bit"), ("u_rx · shreg", "tb_uart.dut.u_rx.shreg[7:0]", "bus8"),
      ("dut · rx_valid", "tb_uart.rx_valid", "bit"), ("dut · rx_frame_err", "tb_uart.rx_frame_err", "bit"),
      ("dut · rx_data", "tb_uart.rx_data[7:0]", "bus8")],
     t0 - BE * 0.3, t0 + BE * 11.4, "05_frame_error.png",
     "Рис. 5. Кадр 0xC7 з помилковим стоп-бітом '0': rx_valid не виставляється, rx_frame_err = 1",
     markers=[(ferrs[0], "frame_err", MARK)])
