library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_testbench is
end entity fsm_testbench;

architecture arch of fsm_testbench is

    -- Component Declaration for the Unit Under Test (UUT)
    component fsm
        Port(
            clock_input : in std_logic;
            reset_input : in std_logic;
            output_signal : out std_logic;
            clear_input : in std_logic;
            interrupt_input : in std_logic;
            error_input : in std_logic;
            start_input : in std_logic
        );
    end component;

    -- Signals to connect to the UUT
    signal clock_mock : std_logic := '0';
    signal reset_mock : std_logic := '0';
    signal clear_mock : std_logic := '0';
    signal interrupt_mock : std_logic := '0';
    signal error_mock : std_logic := '0';
    signal start_mock : std_logic := '0';
    signal output_mock : std_logic := '0';

    constant clock_period : time := 10 ns;
begin
    -- Instantiate the Unit Under Test (UUT)
    uut: entity work.fsm
        Port map (
            clock_input => clock_mock,
            reset_input => reset_mock,
            output_signal => output_mock,
            clear_input => clear_mock,
            interrupt_input => interrupt_mock,
            error_input => error_mock,
            start_input => start_mock
        );

    -- Clock generation process
    p_clock_gen: process is
    begin
        while true loop
            clock_mock <= '0';
            wait for clock_period / 2;
            clock_mock <= '1';
            wait for clock_period / 2;
        end loop;
    end process;

    -- Test sequence process
    p_test: process is
    begin
        report "starting simulation.";
        -- start
        start_mock <= '1', '0' after 10 ns;
        wait for 20 ns;
        -- interrupt
        interrupt_mock <= '1', '0' after 10 ns;
        wait for 10 ns;
        -- error
        error_mock <= '1', '0' after 10 ns;
        wait for 20 ns;
        -- false start
        report "Attempting to start from error state (should not transition).";
        start_mock <= '1', '0' after 10 ns;
        wait for 20 ns;

        -- clear error
        clear_mock <= '1', '0' after 10 ns;
        reset_mock <= '1', '0' after 10 ns;
        wait for 10 ns;

        -- start again
        start_mock <= '1', '0' after 10 ns;
        wait for 20 ns;
        
        -- reset
        reset_mock <= '1', '0' after 10 ns;
        wait for 10 ns;

        start_mock <= '1', '0' after 10 ns;
        wait for 100 ns;
        -- finish simulation
        report "Ending simulation.";
        wait;
    end process;

end architecture;
