library ieee;
use ieee.std_logic_1164.all;

-- one-shot: turns a rising edge of trigger_i into a pulse of one clock tick
entity oneshot is
    port(
        sys_clk, trigger_i, reset: in  std_logic;
        pulse_o: out std_logic);  -- one clock tick long
end entity oneshot;

architecture behav of oneshot is
    signal state, next_state : std_logic;   -- state = now, next_state = after the next clock edge
begin
    -- reset sets state to 0, otherwise state copies next_state at the clock edge
    state_memory: process (reset, sys_clk) is
    begin
        if reset = '1' then
            state <= '0';
        elsif rising_edge(sys_clk) then
            state <= next_state;
        end if;
    end process state_memory;

    -- next_state_process: reset or state = 1 sets next_state to 0,
    -- a rising edge of trigger_i (button pressed) sets next_state to 1
    next_state_process: process (reset, trigger_i, state) is
    begin
        if reset = '1' or state = '1' then
            next_state <= '0';
        elsif rising_edge(trigger_i) then
            next_state <= '1';
        end if;
    end process next_state_process;

    -- pulse_o (output) follows state
    pulse_o <= state;
end architecture behav;
