library ieee;
use ieee.std_logic_1164.all;
use work.globals.all;

entity scancode_decoder is
  port (
    sys_clk : in std_logic;
    char_code : in std_logic_vector(7 downto 0);
    char_ready : in std_logic;
    reset : in std_logic;
    keydigit : out std_logic_vector(3 downto 0);
    keyevent : out key_event_type;
    keytrigger : out std_logic
  );
end scancode_decoder;

architecture behav of scancode_decoder is
  -- ESCAPE: we got E0, the next code belongs to it
  -- BREAK_CODE: we got F0, the key was released and the next code is ignored
  type state_type is (IDLE, ESCAPE, BREAK_CODE);
  signal state, next_state : state_type;

  signal next_keyevent : key_event_type; -- what the current char_code means
  signal next_keydigit : std_logic_vector(3 downto 0);
  signal next_keytrigger : std_logic;
begin

  -- saves the state and the outputs on the rising edge of sys_clk
  storage_process: process (reset, sys_clk)
  begin
    if reset = '1' then
      state <= IDLE;
      keyevent <= KEY_NONE;
      keydigit <= "0000";
      keytrigger <= '0';
    elsif rising_edge(sys_clk) then
      state <= next_state;
      keytrigger <= next_keytrigger;
      -- event and digit only change when there is a new key
      if next_keytrigger = '1' then
        keyevent <= next_keyevent;
        keydigit <= next_keydigit;
      end if;
    end if;
  end process;

  -- the state machine, it decides if a code is a new key press
  next_state_process: process (state, char_ready, char_code, next_keyevent)
  begin
    -- by default nothing happens
    next_state <= state;
    next_keytrigger <= '0';

    if char_ready = '1' then
      case state is
        when IDLE =>
          if char_code = x"E0" then
            next_state <= ESCAPE;
          elsif char_code = x"F0" then
            next_state <= BREAK_CODE;
          elsif next_keyevent /= KEY_NONE and char_code /= x"4A" and char_code /= x"5A" then
          -- 4A and 5A only count behind E0, they are Num / and Num Enter
            -- a normal key was pressed
            next_keytrigger <= '1';
          end if;

        when ESCAPE =>
          if char_code = x"F0" then
            next_state <= BREAK_CODE;
          else
            next_state <= IDLE;
            -- behind E0 we only use Num / (4A) and Num Enter (5A)
            if char_code = x"4A" or char_code = x"5A" then
              next_keytrigger <= '1';
            end if;
          end if;

        when BREAK_CODE =>
          -- the key was released, so we ignore this code
          next_state <= IDLE;
      end case;
    end if;
  end process;

  -- tells what a scancode means, same idea as the table on the slide
  scancode_process: process (char_code)
  begin
    next_keyevent <= KEY_NONE;
    next_keydigit <= "0000";
    case char_code is
      when x"70" => next_keyevent <= KEY_NUM; next_keydigit <= "0000"; -- 0
      when x"69" => next_keyevent <= KEY_NUM; next_keydigit <= "0001"; -- 1
      when x"72" => next_keyevent <= KEY_NUM; next_keydigit <= "0010"; -- 2
      when x"7A" => next_keyevent <= KEY_NUM; next_keydigit <= "0011"; -- 3
      when x"6B" => next_keyevent <= KEY_NUM; next_keydigit <= "0100"; -- 4
      when x"73" => next_keyevent <= KEY_NUM; next_keydigit <= "0101"; -- 5
      when x"74" => next_keyevent <= KEY_NUM; next_keydigit <= "0110"; -- 6
      when x"6C" => next_keyevent <= KEY_NUM; next_keydigit <= "0111"; -- 7
      when x"75" => next_keyevent <= KEY_NUM; next_keydigit <= "1000"; -- 8
      when x"7D" => next_keyevent <= KEY_NUM; next_keydigit <= "1001"; -- 9
      when x"79" => next_keyevent <= KEY_ADD; -- +
      when x"7B" => next_keyevent <= KEY_SUB; -- -
      when x"7C" => next_keyevent <= KEY_MUL; -- *
      when x"4A" => next_keyevent <= KEY_DIV; -- /
      when x"5A" => next_keyevent <= KEY_ENTER; -- Enter
      when x"76" => next_keyevent <= KEY_RESET; -- Esc
      when others => null;
    end case;
  end process;

end behav;



