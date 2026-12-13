library ieee;
use ieee.std_logic_1164.all;

entity keyboard is
  port (
    sys_clk : in std_logic;
    ps2_clk : in std_logic;
    ps2_data : in std_logic;
    reset : in std_logic;
    char_code : out std_logic_vector(7 downto 0);
    char_ready : out std_logic
  );
end keyboard;

architecture behav of keyboard is
  type state_type is (IDLE, DATA_BITS, PARITY, STOP);
  signal state, next_state : state_type;

  signal ps2_clk_n : std_logic; -- inverted ps2 clock
  signal pulse : std_logic; -- one sys_clk tick for every falling edge of ps2_clk

  signal bit_count, next_bit_count : integer range 0 to 7; -- data bits received so far
  signal data, next_data : std_logic_vector(7 downto 0); -- bits are collected here
  signal parity_ok, next_parity_ok : std_logic;
  signal code, next_code : std_logic_vector(7 downto 0); -- last full scancode
  signal ready, next_ready : std_logic;
begin

  -- the oneshot reacts to a rising edge, so we give it the inverted clock
  -- then we get one pulse for every falling edge of ps2_clk
  ps2_clk_n <= not ps2_clk;

  u_oneshot: entity work.oneshot(behav)
    port map (sys_clk => sys_clk, trigger_i => ps2_clk_n, reset => reset, pulse_o => pulse);

  -- saves everything on the rising edge of sys_clk
  storage_process: process (reset, sys_clk)
  begin
    if reset = '1' then
      state <= IDLE;
      bit_count <= 0;
      data <= (others => '0');
      parity_ok <= '0';
      code <= (others => '0');
      ready <= '0';
    elsif rising_edge(sys_clk) then
      state <= next_state;
      bit_count <= next_bit_count;
      data <= next_data;
      parity_ok <= next_parity_ok;
      code <= next_code;
      ready <= next_ready;
    end if;
  end process;

  -- the state machine, it only does something when a pulse comes
  next_state_process: process (state, pulse, ps2_data, bit_count, data, parity_ok, code)
  begin
    -- by default everything keeps its value and ready is 0
    next_state <= state;
    next_bit_count <= bit_count;
    next_data <= data;
    next_parity_ok <= parity_ok;
    next_code <= code;
    next_ready <= '0';

    if pulse = '1' then
      case state is
        when IDLE =>
          -- start bit is always 0
          if ps2_data = '0' then
            next_bit_count <= 0;
            next_state <= DATA_BITS;
          end if;

        when DATA_BITS =>
          -- bits come LSB first, the new bit goes in on the left
          -- after 8 bits the first one is on the right
          next_data <= ps2_data & data(7 downto 1);
          if bit_count = 7 then
            next_state <= PARITY;
          else
            next_bit_count <= bit_count + 1;
          end if;

        when PARITY =>
          -- odd parity: data bits and parity bit together have an odd number of 1s
          next_parity_ok <= data(0) xor data(1) xor data(2) xor data(3) xor data(4) xor data(5) xor data(6) xor data(7) xor ps2_data;
          next_state <= STOP;

        when STOP =>
          -- stop bit is always 1, only then we take the code
          if ps2_data = '1' and parity_ok = '1' then
            next_code <= data;
            next_ready <= '1';
          end if;
          next_state <= IDLE;
      end case;
    end if;
  end process;

  char_code <= code;
  char_ready <= ready;

end behav;






