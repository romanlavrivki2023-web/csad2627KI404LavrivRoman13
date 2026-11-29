--------------------------------------------------------------------------------
-- Тестбенч    : tb_uart
-- Призначення : Функціональна верифікація UART (uart_top).
--
-- Що робить тестбенч:
--   * генерує CLK 25 МГц та сигнал RESET;
--   * ТЕСТ 1 (Tx + петля): подає байти на вхід передавача, лінія TxD
--     замкнена на RxD. Незалежний монітор декодує TxD за еталонною
--     швидкістю і перевіряє формат кадру (старт/дані/стоп),
--     а приймач DUT має прийняти той самий байт;
--   * ТЕСТ 2 (Rx від "іншого пристрою"): процедура uart_send формує
--     кадри зі швидкістю ~31 496 бод (31750 нс/біт), тобто пристрій
--     на 0.8 % швидший за DUT (31 250 бод), і перевіряє,
--     що приймач правильно збирає дані;
--   * ТЕСТ 3: кадр з помилковим стоп-бітом -> очікується rx_frame_err.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_uart is
end entity tb_uart;

architecture sim of tb_uart is
    constant CLK_FREQ  : positive := 25_000_000;
    constant BAUD_RATE : positive := 31_250;
    constant CLK_PER   : time     := 40 ns;                 -- 25 МГц
    -- Період біта зовнішнього пристрою: на 0.8 % коротший за номінальні 32 мкс
    constant BIT_EXT   : time     := 31750 ns;
    -- Фактичний період біта DUT: 50 * 16 * 40 нс = 32000 нс
    constant BIT_DUT   : time     := 50 * 16 * CLK_PER;

    -- Сигнали DUT
    signal clk          : std_logic := '0';
    signal rst          : std_logic := '1';
    signal tx_start     : std_logic := '0';
    signal tx_data      : std_logic_vector(7 downto 0) := (others => '0');
    signal tx_busy      : std_logic;
    signal tx_done      : std_logic;
    signal txd          : std_logic;
    signal rxd          : std_logic;
    signal rx_data      : std_logic_vector(7 downto 0);
    signal rx_valid     : std_logic;
    signal rx_frame_err : std_logic;

    -- Керування лінією RxD: петля (TxD->RxD) або зовнішній пристрій
    signal loopback     : std_logic := '1';
    signal ext_line     : std_logic := '1';

    -- Результат незалежного монітора лінії TxD
    signal mon_byte     : std_logic_vector(7 downto 0) := (others => '0');
    signal mon_valid    : std_logic := '0';

    -- Захоплення результатів приймача (імпульси rx_valid/rx_frame_err короткі)
    signal rx_last      : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_cnt       : natural := 0;
    signal ferr_cnt     : natural := 0;

    signal sim_done     : boolean := false;
    signal errors       : natural := 0;

    type byte_arr is array (natural range <>) of std_logic_vector(7 downto 0);
    constant TX_VECTORS : byte_arr := (x"47", x"B9", x"00", x"FF", x"6C");
    constant RX_VECTORS : byte_arr := (x"3D", x"8A", x"E6", x"52");
begin

    ---------------------------------------------------------------------------
    -- Тестований пристрій
    ---------------------------------------------------------------------------
    dut : entity work.uart_top
        generic map (CLK_FREQ => CLK_FREQ, BAUD_RATE => BAUD_RATE)
        port map (clk => clk, rst => rst,
                  tx_start => tx_start, tx_data => tx_data,
                  tx_busy => tx_busy, tx_done => tx_done, txd => txd,
                  rxd => rxd, rx_data => rx_data,
                  rx_valid => rx_valid, rx_frame_err => rx_frame_err);

    rxd <= txd when loopback = '1' else ext_line;

    ---------------------------------------------------------------------------
    -- Генератор тактового сигналу
    ---------------------------------------------------------------------------
    clk <= not clk after CLK_PER / 2 when not sim_done else '0';

    ---------------------------------------------------------------------------
    -- Незалежний монітор лінії TxD: чекає спаду, стробує в середині кожного
    -- біта з періодом BIT_DUT, перевіряє старт- і стоп-біти.
    ---------------------------------------------------------------------------
    tx_monitor : process
        variable b : std_logic_vector(7 downto 0);
    begin
        mon_valid <= '0';
        wait until falling_edge(txd) and loopback = '1';
        wait for BIT_DUT / 2;
        assert txd = '0' report "MON: start bit is not '0'" severity error;
        for i in 0 to 7 loop
            wait for BIT_DUT;
            b(i) := txd;                        -- LSB first
        end loop;
        wait for BIT_DUT;
        assert txd = '1' report "MON: stop bit is not '1'" severity error;
        mon_byte  <= b;
        mon_valid <= '1';
        wait for 1 ns;
    end process tx_monitor;

    ---------------------------------------------------------------------------
    -- Лічильники прийнятих кадрів та помилок кадру
    ---------------------------------------------------------------------------
    rx_capture : process (clk)
    begin
        if rising_edge(clk) then
            if rx_valid = '1' then
                rx_last <= rx_data;
                rx_cnt  <= rx_cnt + 1;
            end if;
            if rx_frame_err = '1' then
                ferr_cnt <= ferr_cnt + 1;
            end if;
        end if;
    end process rx_capture;

    ---------------------------------------------------------------------------
    -- Основний сценарій
    ---------------------------------------------------------------------------
    stimulus : process
        variable err_cnt : natural := 0;

        -- Передача байта через DUT і перевірка монітором та приймачем
        procedure send_via_dut (constant d : in std_logic_vector(7 downto 0)) is
        begin
            wait until rising_edge(clk);
            tx_data  <= d;
            tx_start <= '1';
            wait until rising_edge(clk);
            tx_start <= '0';
            -- чекаємо кінця кадру: монітор TxD і приймач вже мають результат
            wait until tx_done = '1';
            wait for 1 us;
            if rx_last /= d or ferr_cnt /= 0 then
                report "TEST1 FAIL: sent 0x" & to_hstring(d) &
                       ", received 0x" & to_hstring(rx_last) severity error;
                err_cnt := err_cnt + 1;
            elsif mon_byte /= d then
                report "TEST1 FAIL: TxD monitor decoded 0x" & to_hstring(mon_byte)
                       severity error;
                err_cnt := err_cnt + 1;
            else
                report "TEST1 OK  : 0x" & to_hstring(d) & " -> TxD (mon 0x" &
                       to_hstring(mon_byte) & ") -> RxD -> 0x" & to_hstring(rx_last);
            end if;
            wait for 40 us;                      -- пауза між кадрами
        end procedure;

        -- Імітація зовнішнього пристрою: формування кадру 8N1 на ext_line
        procedure uart_send (constant d        : in std_logic_vector(7 downto 0);
                             constant stop_bit : in std_logic := '1') is
        begin
            ext_line <= '0';  wait for BIT_EXT;           -- старт-біт
            for i in 0 to 7 loop
                ext_line <= d(i); wait for BIT_EXT;       -- дані, LSB first
            end loop;
            ext_line <= stop_bit; wait for BIT_EXT;       -- стоп-біт
            ext_line <= '1';
        end procedure;
    begin
        -- Скидання
        rst <= '1';
        wait for 200 ns;
        wait until rising_edge(clk);
        rst <= '0';
        wait for 1 us;

        -- ТЕСТ 1: передавач + петля
        report "=== TEST 1: Tx transmit (loopback TxD->RxD) ===";
        loopback <= '1';
        for i in TX_VECTORS'range loop
            send_via_dut(TX_VECTORS(i));
        end loop;

        -- ТЕСТ 2: приймач, дані від зовнішнього пристрою
        report "=== TEST 2: Rx receive from external device ===";
        loopback <= '0';
        wait for 5 us;
        for i in RX_VECTORS'range loop
            uart_send(RX_VECTORS(i));
            wait for 1 us;
            if rx_cnt = TX_VECTORS'length + i + 1 and rx_last = RX_VECTORS(i) then
                report "TEST2 OK  : ext 0x" & to_hstring(RX_VECTORS(i)) &
                       " -> rx_data = 0x" & to_hstring(rx_last);
            else
                report "TEST2 FAIL: expected 0x" & to_hstring(RX_VECTORS(i)) &
                       ", got 0x" & to_hstring(rx_last) severity error;
                err_cnt := err_cnt + 1;
            end if;
            wait for 3 us;
        end loop;

        -- ТЕСТ 3: помилка кадру (стоп-біт = '0')
        report "=== TEST 3: frame with bad stop bit ===";
        uart_send(x"C7", '0');
        wait for 1 us;
        if ferr_cnt = 1 then
            report "TEST3 OK  : rx_frame_err asserted";
        else
            report "TEST3 FAIL: rx_frame_err not asserted" severity error;
            err_cnt := err_cnt + 1;
        end if;
        wait for 60 us;

        errors <= err_cnt;
        wait for 1 ns;
        if err_cnt = 0 then
            report "=== ALL TESTS PASSED ===";
        else
            report "=== ERRORS: " & integer'image(err_cnt) & " ===" severity error;
        end if;
        sim_done <= true;
        wait for 100 ns;
        finish;
    end process stimulus;

end architecture sim;
