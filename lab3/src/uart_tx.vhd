--------------------------------------------------------------------------------
-- Модуль      : uart_tx
-- Призначення : Передавач UART, формат кадру 8N1
--               (1 старт-біт '0', 8 біт даних LSB first, без парності,
--               1 стоп-біт '1'). Лінія в стані спокою = '1'.
--
-- Автомат станів (FSM):
--   IDLE  --tx_start=1-->  START  --16 tick-->  DATA  --8 біт-->  STOP
--     ^                                                            |
--     +------------------------16 tick (tx_done=1)-----------------+
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_tx is
    generic (
        DATA_BITS  : positive := 8;   -- кількість біт даних у кадрі
        OVERSAMPLE : positive := 16   -- скільки os_tick припадає на один біт
    );
    port (
        clk      : in  std_logic;                               -- системний такт
        rst      : in  std_logic;                               -- синхронне скидання
        os_tick  : in  std_logic;                               -- строб від uart_baud_gen
        tx_start : in  std_logic;                               -- запит на передачу (1 такт)
        tx_data  : in  std_logic_vector(DATA_BITS - 1 downto 0);-- байт для передачі
        tx       : out std_logic;                               -- послідовний вихід TxD
        tx_busy  : out std_logic;                               -- '1' поки йде передача
        tx_done  : out std_logic                                -- імпульс 1 такт: кадр передано
    );
end entity uart_tx;

architecture rtl of uart_tx is
    -- Стани автомата передавача
    type state_t is (S_IDLE, S_START, S_DATA, S_STOP);
    signal state : state_t := S_IDLE;

    -- Лічильник os_tick всередині одного біта (0..15)
    signal tick_cnt : natural range 0 to OVERSAMPLE - 1 := 0;
    -- Номер поточного біта даних (0..7)
    signal bit_idx  : natural range 0 to DATA_BITS - 1 := 0;
    -- Зсувний регістр: захоплює tx_data на старті, зсувається вправо (LSB first)
    signal shreg    : std_logic_vector(DATA_BITS - 1 downto 0) := (others => '0');
    -- Регістр виходу (без комбінаційних "голок" на лінії TxD)
    signal tx_reg   : std_logic := '1';
begin

    tx      <= tx_reg;
    tx_busy <= '0' when state = S_IDLE else '1';

    fsm : process (clk)
    begin
        if rising_edge(clk) then
            tx_done <= '0';                        -- за замовчуванням строб неактивний

            if rst = '1' then
                state    <= S_IDLE;
                tick_cnt <= 0;
                bit_idx  <= 0;
                shreg    <= (others => '0');
                tx_reg   <= '1';                   -- лінія у стані спокою
            else
                case state is

                    -- Очікування запиту: лінія = '1'
                    when S_IDLE =>
                        tx_reg <= '1';
                        if tx_start = '1' then
                            shreg    <= tx_data;   -- фіксуємо дані
                            tick_cnt <= 0;
                            state    <= S_START;
                        end if;

                    -- Старт-біт: тримаємо '0' протягом 16 os_tick
                    when S_START =>
                        tx_reg <= '0';
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE - 1 then
                                tick_cnt <= 0;
                                bit_idx  <= 0;
                                state    <= S_DATA;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                    -- Біти даних: виводимо shreg(0), після кожного біта зсув
                    when S_DATA =>
                        tx_reg <= shreg(0);
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE - 1 then
                                tick_cnt <= 0;
                                shreg    <= '0' & shreg(DATA_BITS - 1 downto 1);
                                if bit_idx = DATA_BITS - 1 then
                                    state <= S_STOP;
                                else
                                    bit_idx <= bit_idx + 1;
                                end if;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                    -- Стоп-біт: тримаємо '1' протягом 16 os_tick
                    when S_STOP =>
                        tx_reg <= '1';
                        if os_tick = '1' then
                            if tick_cnt = OVERSAMPLE - 1 then
                                tick_cnt <= 0;
                                tx_done  <= '1';
                                state    <= S_IDLE;
                            else
                                tick_cnt <= tick_cnt + 1;
                            end if;
                        end if;

                end case;
            end if;
        end if;
    end process fsm;

end architecture rtl;
