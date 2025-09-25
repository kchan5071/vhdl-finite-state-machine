library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package fsm_pkg is
    component fsm
        Port(
            clock_input : in std_logic;  -- clock input (not used in this example
            reset_input : in std_logic;  -- reset input (not used in this example
            output_signal : out std_logic;  -- output signal (not used in this example
            clear_input : in std_logic;  -- clear input (not used in this example
            interrupt_input : in std_logic;
            error_input : in std_logic;
            start_input : in std_logic  -- interrupt input (not used in this example
        );
    end component;
end package fsm_pkg;