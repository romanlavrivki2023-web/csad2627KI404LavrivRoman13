--------------------------------------------------------------------------------
-- Модуль      : uart_rx
-- Призначення : Приймач UART, формат 8N1, передискретизація 16x.
--
-- Логіка роботи:
--   1. Вхід rx пропускається через 2-тригерний синхронізатор
--      (захист від метастабільності, бо лінія асинхронна).
--   2. IDLE : чекаємо спадаючого фронту (1 -> 0) - початок старт-біта.
--   3. START: відраховуємо 8 os_tick (середина старт-біта) і повторно
--             перевіряємо лінію. Якщо '1' - це завада, повертаємось в IDLE.
--   4. DATA : кожні 16 os_tick (середина кожного біта) зчитуємо біт
--             і вдвигаємо в зсувний регістр зліва (LSB приходить першим).
--   5. STOP : через 16 os_tick перевіряємо стоп-біт. '1' - кадр коректний
--             (rx_valid = 1), '0' - помилка кадру (rx_frame_err = 1).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_rx is
    generic (
        DATA_BITS  : positive := 8;
        OVERSAMPLE : positive := 16
    );
    port (
        clk          : in  std_logic;                                -- системний такт
        rst          : in  std_logic;                                -- синхронне скидання
        os_tick      : in  std_logic;                                -- строб від uart_baud_gen
        rx           : in  std_logic;                                -- послідовний вхід RxD
        rx_data      : out std_logic_vector(DATA_BITS - 1 downto 0); -- прийнятий байт
        rx_valid     : out std_logic;                                -- імпульс 1 такт: байт готовий
        rx_frame_err : out std_logic                                 -- імпульс 1 такт: невірний стоп-біт
    );
end entity uart_rx;

architecture rtl of uart_rx is
    type state_t is (S_IDLE, S_START, S_DATA, S_STOP);
    signal state : state_t := S_IDLE;

    -- Синхронізатор асинхронного входу (2 тригери) + попереднє значення
    signal rx_meta, rx_sync, rx_prev : std_logic := '1';

    signal tick_cnt : natural range 0 to OVERSAMPLE - 1 := 0;  -- os_tick у межах біта
    signal bit_idx  : natural range 0 to DATA_BITS - 1 := 0;   -- номер біта даних
    signal shreg    : std_logic_vector(DATA_BITS - 1 downto 0) := (others => '0');
begin

    -- Синхронізація входу rx з доменом clk
    sync : process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                rx_meta <= '1';
                rx_sync <= '1';
                rx_prev <= '1';
            else
                rx_meta <= rx;
                rx_sync <= rx_meta;
                rx_prev <= rx_sync;
            end if;
        end if;
    end process sync;

    fsm : process (clk)
    begin
        if rising_edge(clk) then
            rx_valid     <= '0';
            rx_frame_err <= '0';

            if rst = '1' then
                state    <= S_IDLE;
                tick_cnt <= 0;
                bit_idx  <= 0;
                shreg    <= (others => '0');
                rx_data  <= (others => '0');
            else
                case state is

                    -- Пошук спадаючого фронту старт-біта
                    when S_IDLE =>
                        if rx_prev = '1' and rx_sync = '0' then
                            tick_cnt <= 0;
                            state    <= S_START;
                        end if;

                    -- Перевірка старт-біта в його середині (8 os_tick)
                    when S_START =>
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE / 2 - 1 then
                                tick_cnt <= 0;
                                if rx_sync = '0' then
                                    bit_idx <= 0;
                                    state   <= S_DATA;   -- справжній старт-біт
                                else
                                    state   <= S_IDLE;   -- короткий імпульс-завада
                                end if;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                    -- Зчитування 8 біт у середині кожного біта
                    when S_DATA =>
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE - 1 then
                                tick_cnt <= 0;
                                shreg    <= rx_sync & shreg(DATA_BITS - 1 downto 1);
                                if bit_idx = DATA_BITS - 1 then
                                    state <= S_STOP;
                                else
                                    bit_idx <= bit_idx + 1;
                                end if;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                    -- Перевірка стоп-біта
                    when S_STOP =>
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE - 1 then
                                tick_cnt <= 0;
                                rx_data  <= shreg;
                                if rx_sync = '1' then
                                    rx_valid     <= '1';
                                else
                                    rx_frame_err <= '1';
                                end if;
                                state <= S_IDLE;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                end case;
            end if;
        end if;
    end process fsm;

end architecture rtl;
