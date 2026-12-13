library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.globals.all;

entity central_logic_tb is
end central_logic_tb;

architecture behav of central_logic_tb is
  signal sys_clk : std_logic := '0';
  signal reset : std_logic := '0';
  signal keydigit : std_logic_vector(3 downto 0) := (others => '0');
  signal keyevent : key_event_type := KEY_NONE;
  signal keytrigger : std_logic := '0';
  signal op1 : std_logic_vector(7 downto 0);
  signal op2 : std_logic_vector(7 downto 0);
  signal result : std_logic_vector(15 downto 0);
  signal negative : std_logic;
  signal show_result : std_logic;
begin

  uut: entity work.central_logic(behav)
    port map (sys_clk => sys_clk, reset => reset, keydigit => keydigit, keyevent => keyevent,
              keytrigger => keytrigger, op1 => op1, op2 => op2, result => result,
              negative => negative, show_result => show_result);

  clock_process: process
  begin
    sys_clk <= '0'; wait for 5 ns;
    sys_clk <= '1'; wait for 5 ns;
  end process;

  stimulus: process
    -- presses one key like the scancode decoder does:
    -- keytrigger is high for one clock tick, keyevent and keydigit stay
    procedure press(e : in key_event_type; d : in integer) is
    begin
      keyevent <= e;
      keydigit <= std_logic_vector(to_unsigned(d, 4));
      keytrigger <= '1';
      wait for 10 ns;
      keytrigger <= '0';
      wait for 90 ns;
    end procedure;
  begin
    reset <= '1';
    wait for 100 ns;
    reset <= '0';
    wait for 100 ns;

    -- 5 + 3 = 8 (every key takes 100 ns, this block starts at 200 ns)
    press(KEY_NUM, 5);   -- op1 = 5
    press(KEY_ADD, 0);   -- operator +, now operand 2
    press(KEY_NUM, 3);   -- op2 = 3, result = 8
    press(KEY_ENTER, 0); -- show_result = 1, result stays 8
    press(KEY_NUM, 7);   -- ignored, nothing changes
    press(KEY_ADD, 0);   -- ignored, nothing changes
    press(KEY_RESET, 0); -- ESC: op1 = 0, op2 = 0, show_result = 0

    -- 12 * 34 = 408 (starts at 900 ns)
    press(KEY_NUM, 1);   -- op1 = 1
    press(KEY_NUM, 2);   -- op1 = 12
    press(KEY_MUL, 0);
    press(KEY_NUM, 3);   -- op2 = 3
    press(KEY_NUM, 4);   -- op2 = 34
    press(KEY_ENTER, 0); -- show_result = 1, result = 408
    press(KEY_RESET, 0); -- ESC, everything is 0 again

    -- 1 - 99 = -98 (starts at 1600 ns)
    press(KEY_NUM, 1);   -- op1 = 1
    press(KEY_SUB, 0);
    press(KEY_NUM, 9);   -- op2 = 9
    press(KEY_NUM, 9);   -- op2 = 99
    press(KEY_ENTER, 0); -- show_result = 1, result = 98, negative = 1
    press(KEY_RESET, 0); -- ESC, negative = 0 again

    -- wrong keys (starts at 2200 ns)
    press(KEY_NUM, 1);   -- op1 = 1
    press(KEY_NUM, 2);   -- op1 = 12
    press(KEY_NUM, 3);   -- 123 is more than 99, ignored, op1 stays 12
    press(KEY_ENTER, 0); -- Enter in operand 1 is ignored, show_result stays 0
    press(KEY_ADD, 0);   -- operator +, now operand 2
    press(KEY_NUM, 7);   -- op2 = 7
    press(KEY_SUB, 0);   -- a second operator is ignored, the operator stays +
    press(KEY_NUM, 0);   -- op2 = 70
    press(KEY_ENTER, 0); -- show_result = 1, result = 82 (12 + 70)
    press(KEY_RESET, 0); -- ESC

    -- 99 / 2 = 49 (starts at 3200 ns)
    press(KEY_NUM, 9);   -- op1 = 9
    press(KEY_NUM, 9);   -- op1 = 99
    press(KEY_DIV, 0);
    press(KEY_NUM, 2);   -- op2 = 2
    press(KEY_ENTER, 0); -- show_result = 1, result = 49
    press(KEY_RESET, 0); -- ESC

    -- 7 / 0, division by 0 (starts at 3800 ns)
    press(KEY_NUM, 7);   -- op1 = 7
    press(KEY_DIV, 0);
    press(KEY_NUM, 0);   -- op2 = 0
    press(KEY_ENTER, 0); -- show_result = 1, result = 0
    press(KEY_RESET, 0); -- ESC

    -- reset with the button in the middle of a calculation (starts at 4300 ns)
    press(KEY_NUM, 4);   -- op1 = 4
    press(KEY_ADD, 0);
    press(KEY_NUM, 4);   -- op2 = 4, result = 8
    reset <= '1';        -- like pressing KEY1
    wait for 30 ns;
    reset <= '0';        -- op1 = 0, op2 = 0, result = 0, show_result = 0
    wait for 100 ns;

    wait;
  end process;

end behav;



