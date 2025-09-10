library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm is
    Port(
        -- Generally ports would go here, but for this example we are using internal signals
        clock_input : in std_logic;  -- clock input (not used in this example
        reset_input : in std_logic;  -- reset input (not used in this example
        output_signal : out std_logic  -- output signal (not used in this example
    );
end entity fsm;



architecture arch of fsm is
--set states
type t_state is (Ready, Running, Idle, Stopped, Error, Done); --defining enum for states
signal state : t_state := Ready; --initial state

--set attributes for synthesis tools
attribute fsm_encoding : string; --synthesis attribute
attribute fsm_encoding of state : signal is "one-hot"; -- set one-hot encoding

--set inputs and outputs
signal start, reset_signal, error_detected, interrupt, clear : boolean := false; --inputs
signal is_finished : boolean := false; --output

--set work dummy
signal dummy : integer := 0; --dummy signal for synthesis tools

begin
    p_fsm: process is
    begin
        case state is
            when Ready =>
                if start = true then
                    report "Starting process.";
                    state <= Running;
                end if;

            when Running =>
                if reset_signal = true then
                    report "Resetting from running state.";
                    state <= Stopped;
                elsif error_detected = true then
                    report "Error detected! Transitioning to error state.";
                    state <= Error;
                elsif is_finished = true then
                    report "Process finished successfully.";
                    state <= Done;
                elsif interrupt = true then
                    report "Process interrupted. Going to idle state.";
                    state <= Idle;
                else
                end if;

            when Stopped =>
                if reset_signal = true then
                    report "Resetting from stopped state.";
                    state <= Ready;
                end if;

            when Error =>
                if clear = true then
                    report "all clear from error state.";
                    state <= Stopped;
                end if;

            when Idle =>
                if interrupt = false then
                    report "Resuming from idle state.";
                    state <= Running;
                end if;

            when Done =>
                if reset_signal = true then
                    report "Process completed successfully.";
                    state <= Ready;
                end if;

            when others =>
                state <= Error; --fallback to error state for safety

        end case;

        wait for 5 ns; --wait time for simulation purposes

    end process;

    p_finish_observer: process is
    begin
        wait until dummy = 10;
        is_finished <= true;
        wait for 10 ns;
        is_finished <= false;
    end process;

    p_output_manager: process is
    begin
        case state is
            when Running =>
                dummy <= dummy + 1;
            when Done =>
                output_signal <= '1';
            when Stopped | Error =>
                dummy <= 0;
                output_signal <= '0';
            when Ready | Idle =>
                output_signal <= '0';
            when others =>
                output_signal <= '0';
        end case;
        wait for 5 ns;
    end process;

    p_reset: process(reset_input) is
    begin
        if reset_input = '1' then
            reset_signal <= true;
            report "Asynchronous reset activated. Returning to Ready state.";
        else
            reset_signal <= false;
        end if;
        
    end process;

    p_test: process is
    begin
        start <= true;
        -- report "Start signal: " & boolean'image(start);
        -- report "Current state: " & t_state'image(state);
        wait for 10 ns;
        start <= false;

        interrupt <= true;
        wait for 10 ns;
        interrupt <= false;
        wait for 70 ns;

        -- reset_signal <= true;
        -- wait for 20 ns;
        -- reset_signal <= false;

        start <= true;
        wait for 10 ns;
        start <= false;

        wait for 10 ns;
        error_detected <= true;
        wait for 10 ns;
        error_detected <= false;
        clear <= true;
        wait for 10 ns;
        -- reset_signal <= true;
        clear <= false;
        wait for 15 ns;
        -- reset_signal <= false;
        start <= true;

        wait for 10 ns;
        start <= false;
    
        wait;
    end process;



end architecture;