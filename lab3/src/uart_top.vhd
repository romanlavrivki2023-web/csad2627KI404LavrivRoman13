--------------------------------------------------------------------------------
-- Модуль      : uart_top
-- Призначення : Верхній рівень UART: спільний дільник частоти,
--               передавач uart_tx і приймач uart_rx.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity uart_top is
    generic (
        CLK_FREQ  : positive := 25_000_000;
        BAUD_RATE : positive := 31_250
    );
    port (
        clk          : in  std_logic;
        rst          : in  std_logic;
        -- інтерфейс передавача
        tx_start     : in  std_logic;
        tx_data      : in  std_logic_vector(7 downto 0);
        tx_busy      : out std_logic;
        tx_done      : out std_logic;
        txd          : out std_logic;                      -- лінія TxD
        -- інтерфейс приймача
        rxd          : in  std_logic;                      -- лінія RxD
        rx_data      : out std_logic_vector(7 downto 0);
        rx_valid     : out std_logic;
        rx_frame_err : out std_logic
    );
end entity uart_top;

architecture rtl of uart_top is
    constant OVERSAMPLE : positive := 16;
    signal os_tick : std_logic;
begin

    -- Дільник частоти: 25 МГц -> 31250*16 Гц
    u_baud : entity work.uart_baud_gen
        generic map (CLK_FREQ => CLK_FREQ, BAUD_RATE => BAUD_RATE, OVERSAMPLE => OVERSAMPLE)
        port map (clk => clk, rst => rst, os_tick => os_tick);

    -- Передавач
    u_tx : entity work.uart_tx
        generic map (DATA_BITS => 8, OVERSAMPLE => OVERSAMPLE)
        port map (clk => clk, rst => rst, os_tick => os_tick,
                  tx_start => tx_start, tx_data => tx_data,
                  tx => txd, tx_busy => tx_busy, tx_done => tx_done);

    -- Приймач
    u_rx : entity work.uart_rx
        generic map (DATA_BITS => 8, OVERSAMPLE => OVERSAMPLE)
        port map (clk => clk, rst => rst, os_tick => os_tick,
                  rx => rxd, rx_data => rx_data,
                  rx_valid => rx_valid, rx_frame_err => rx_frame_err);

end architecture rtl;
