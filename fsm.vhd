library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use std.env.finish;
use std.env.all;


entity fsm is
    Port(
        clock_input : in std_logic;  -- clock input (not used in this example
        reset_input : in std_logic;  -- reset input (not used in this example
        output_signal : out std_logic;  -- output signal (not used in this example
        clear_input : in std_logic;  -- clear input (not used in this example
        interrupt_input : in std_logic;
        error_input : in std_logic;
        start_input : in std_logic  -- interrupt input (not used in this example
    );
end entity fsm;

architecture fsm_arch of fsm is
--set states
type t_state is (Ready, Running, Idle, Stopped, Error, Done); --defining enum for states
signal state : t_state := Ready; --initial state

--set attributes for synthesis tools
attribute fsm_encoding : string; --synthesis attribute
attribute fsm_encoding of state : signal is "one-hot"; -- set one-hot encoding

--set internal finish flag
signal is_finished : boolean := false; --output

--process internal signals
signal reset_line : boolean := false; --internal reset line
signal clear_line : boolean := false; --internal clear line
signal error_line : boolean := false; --internal error line
signal start_line : boolean := false; --internal start line
signal interrupt_line : boolean := false; --internal interrupt line

--double flop for reset and finish detection
signal is_finished_meta_flip : boolean := false;
signal reset_meta_flip : boolean := false;
signal clear_meta_flip : boolean := false;
signal error_meta_flip : boolean := false;
signal interrupt_meta_flip : boolean := false;
signal start_meta_flip : boolean := false;

--set work dummy
signal dummy : integer := 0; --dummy signal for synthesis tools

begin
    p_fsm: process(clock_input) is
    begin

        case state is
            when Ready =>
                if start_line = true then
                    report "Starting process.";
                    state <= Running;
                end if;

            when Running =>
                if reset_line = true then
                    report "Resetting from running state.";
                    state <= Ready;
                elsif error_line = true then
                    report "Error detected! Transitioning to error state.";
                    state <= Error;
                elsif is_finished = true then
                    report "Process finished successfully.";
                    state <= Done;
                elsif interrupt_line = true then
                    report "Process interrupted. Going to idle state.";
                    state <= Idle;
                else
                end if;

            when Stopped =>
                if reset_line = true then
                    report "Resetting from stopped state.";
                    state <= Ready;
                end if;

            when Error =>
                if clear_line = true then
                    report "all clear from error state.";
                    state <= Stopped;
                end if;

            when Idle =>
                if interrupt_line = false then
                    report "Resuming from idle state.";
                    state <= Running;
                end if;

            when Done =>
                if reset_line = true then
                    report "Process completed successfully.";
                    state <= Ready;
                end if;

            when others =>
                state <= Error; --fallback to error state for safety

        end case;

    end process;

    p_output_manager: process(clock_input) is
    begin

        case state is
            when Running =>
                dummy <= dummy + 1;
            when Done =>
                output_signal <= '1';
                dummy <= 0;
            when Stopped | Error | Ready =>
                dummy <= 0;
                output_signal <= '0';
            when Idle =>
                output_signal <= '0';
            when others =>
                output_signal <= '0';
        end case;
    end process;

    p_finish_observer: process(clock_input) is
    begin
        if dummy = 10 and rising_edge(clock_input) then
            is_finished_meta_flip <= true;
            is_finished <= is_finished_meta_flip;
        else
            is_finished_meta_flip <= false;
            is_finished <= is_finished_meta_flip;
        end if;
    end process;

    p_clear: process(clear_input, clock_input) is
    begin
        if clear_input = '1' and rising_edge(clock_input) then
            clear_meta_flip <= false;
            clear_line <= clear_meta_flip;
        else
            clear_meta_flip <= true;
            clear_line <= clear_meta_flip;
        end if;
    end process;

    p_reset: process(reset_input, clock_input) is
    begin
        if reset_input = '1' and rising_edge(clock_input) then
            reset_meta_flip <= true;
            reset_line <= reset_meta_flip;
        else
            reset_meta_flip <= false;
            reset_line <= reset_meta_flip;
        end if;
    end process;

    p_error_check: process(error_input, clock_input) is
    begin
        if error_input = '1' and rising_edge(clock_input) then
            error_meta_flip <= true;
            error_line <= error_meta_flip;
        else
            error_meta_flip <= false;
            error_line <= error_meta_flip;
        end if;
    end process;

    p_start: process(start_input, clock_input) is
    begin
        if start_input = '1' and rising_edge(clock_input) then
            start_meta_flip <= true;
            start_line <= start_meta_flip;
        else
            start_meta_flip <= false;
            start_line <= start_meta_flip;
        end if;
    end process;

    p_interrupt: process(interrupt_input, clock_input) is
    begin
        if interrupt_input = '1' and rising_edge(clock_input) then
            interrupt_meta_flip <= true;
            interrupt_line <= interrupt_meta_flip;
        else
            interrupt_meta_flip <= false;
            interrupt_line <= interrupt_meta_flip;
        end if;
    end process;

end architecture;