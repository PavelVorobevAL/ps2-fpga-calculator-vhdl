library ieee;
use ieee.std_logic_1164.all;
use work.globals.all;

entity calculator_top is
  port (
    clock : in std_logic;
    reset_N : in std_logic;
    ps2_clk : in std_logic;
    ps2_data : in std_logic;
    hex3 : out std_logic_vector(6 downto 0);
    hex2 : out std_logic_vector(6 downto 0);
    hex1 : out std_logic_vector(6 downto 0);
    hex0 : out std_logic_vector(6 downto 0)
  );
end calculator_top;

architecture behav of calculator_top is
  signal reset : std_logic;

  signal char_code : std_logic_vector(7 downto 0); -- from the keyboard driver
  signal char_ready : std_logic;

  signal keydigit : std_logic_vector(3 downto 0); -- from the scancode decoder
  signal keyevent : key_event_type;
  signal keytrigger : std_logic;

  signal op1 : std_logic_vector(7 downto 0); -- from the central logic
  signal op2 : std_logic_vector(7 downto 0);
  signal result : std_logic_vector(15 downto 0);
  signal negative : std_logic;
  signal div_error : std_logic;
  signal show_result : std_logic;

  -- the segments of the numbers, 1 = segment on
  signal op1_h, op1_l : std_logic_vector(6 downto 0);
  signal op2_h, op2_l : std_logic_vector(6 downto 0);
  signal res_hh, res_hl, res_lh, res_ll : std_logic_vector(6 downto 0);

  -- what the four displays show, 1 = segment on
  signal seg3, seg2, seg1, seg0 : std_logic_vector(6 downto 0);

  constant SEG_OFF : std_logic_vector(6 downto 0) := "0000000"; -- nothing
  constant SEG_MINUS : std_logic_vector(6 downto 0) := "1000000"; -- only the middle segment
begin
  reset <= not reset_N; -- KEY1 is active low

  u_keyboard: entity work.keyboard(behav)
    port map (sys_clk => clock, ps2_clk => ps2_clk, ps2_data => ps2_data, reset => reset,
              char_code => char_code, char_ready => char_ready);

  u_decoder: entity work.scancode_decoder(behav)
    port map (sys_clk => clock, char_code => char_code, char_ready => char_ready, reset => reset,
              keydigit => keydigit, keyevent => keyevent, keytrigger => keytrigger);

  u_central: entity work.central_logic(behav)
    port map (sys_clk => clock, reset => reset, keydigit => keydigit, keyevent => keyevent,
              keytrigger => keytrigger, op1 => op1, op2 => op2, result => result,
              negative => negative, div_error => div_error, show_result => show_result);

  u_dec_op1: entity work.dec8_to_7seg
    port map (dec => op1, seg_h => op1_h, seg_l => op1_l);

  u_dec_op2: entity work.dec8_to_7seg
    port map (dec => op2, seg_h => op2_h, seg_l => op2_l);

  u_dec_res: entity work.dec16_to_7seg(behav)
    port map (dec => result, seg_h_h => res_hh, seg_h_l => res_hl, seg_l_h => res_lh, seg_l_l => res_ll);

  -- chooses what the four displays show
    display_process: process (show_result, div_error, negative, op1_h, op1_l, op2_h, op2_l, res_hh, res_hl, res_lh, res_ll)
	 
  begin
    if show_result = '0' then
      -- while typing: operand 1 on the left, operand 2 on the right
      seg3 <= op1_h;
      seg2 <= op1_l;
      seg1 <= op2_h;
      seg0 <= op2_l;
	 elsif div_error = '1' then
      -- division by 0: all four displays show the minus
      seg3 <= SEG_MINUS;
      seg2 <= SEG_MINUS;
      seg1 <= SEG_MINUS;
      seg0 <= SEG_MINUS;
    elsif negative = '1' then
      -- negative result: HEX3 is off, HEX2 shows the minus, the size is on HEX1 and HEX0
      seg3 <= SEG_OFF;
      seg2 <= SEG_MINUS;
      seg1 <= res_lh;
      seg0 <= res_ll;
    else
      -- the result on all four displays
      seg3 <= res_hh;
      seg2 <= res_hl;
      seg1 <= res_lh;
      seg0 <= res_ll;
    end if;
  end process;

  -- the segments are active low on the board
  hex3 <= not seg3;
  hex2 <= not seg2;
  hex1 <= not seg1;
  hex0 <= not seg0;
end behav;



