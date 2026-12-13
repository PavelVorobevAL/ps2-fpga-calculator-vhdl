library ieee;
use ieee.std_logic_1164.all;
use work.globals.all;

entity central_logic is
  port (
    sys_clk : in std_logic;
    reset : in std_logic;
    keydigit : in std_logic_vector(3 downto 0);
    keyevent : in key_event_type;
    keytrigger : in std_logic;
    op1 : out std_logic_vector(7 downto 0); -- operand 1
    op2 : out std_logic_vector(7 downto 0); -- operand 2
    result : out std_logic_vector(15 downto 0);
    negative : out std_logic; -- 1 if the result is below 0
    div_error : out std_logic; -- 1 if we divide by 0
    show_result : out std_logic -- 1 if the calculation is finished
  );
end central_logic;

architecture behav of central_logic is
  type state_type is (INPUT_OP1, INPUT_OP2, FINISHED, DO_RESET);
  signal state, next_state : state_type;

  signal operator, next_operator : operator_type;

  signal clear : std_logic; -- 1 while the state is DO_RESET, clears the operands
  signal sr_reset : std_logic; -- reset of the two shift registers

  signal trigger1, trigger2 : std_logic; -- keytrigger for operand 1 and operand 2
  signal operand1, operand2 : std_logic_vector(7 downto 0);
  signal max_val : std_logic_vector(7 downto 0);
begin
  max_val <= x"63"; -- 99

  -- saves the state and the operator on the rising edge of sys_clk
  state_storage: process (reset, sys_clk)
  begin
    if reset = '1' then
      state <= INPUT_OP1;
      operator <= ADD;
      clear <= '0';
    elsif rising_edge(sys_clk) then
      state <= next_state;
      operator <= next_operator;
      if next_state = DO_RESET then
        clear <= '1';
      else
        clear <= '0';
      end if;
    end if;
  end process;

  -- the state machine, it checks if the keys come in the right order
  next_state_process: process (state, operator, keytrigger, keyevent)
  begin
    next_state <= state;
    next_operator <= operator;

    if keytrigger = '1' and keyevent = KEY_RESET then
      -- ESC works in every state
      next_state <= DO_RESET;
    else
      case state is
        when INPUT_OP1 =>
          -- numbers go into operand 1, an operator ends the input
          if keytrigger = '1' then
            case keyevent is
              when KEY_ADD =>
                next_operator <= ADD;
                next_state <= INPUT_OP2;
              when KEY_SUB =>
                next_operator <= SUB;
                next_state <= INPUT_OP2;
              when KEY_MUL =>
                next_operator <= MUL;
                next_state <= INPUT_OP2;
              when KEY_DIV =>
                next_operator <= DIV;
                next_state <= INPUT_OP2;
              when others =>
                null;
            end case;
          end if;

        when INPUT_OP2 =>
          -- numbers go into operand 2, Enter shows the result
          if keytrigger = '1' and keyevent = KEY_ENTER then
            next_state <= FINISHED;
          end if;

        when FINISHED =>
          -- only ESC leaves this state
          null;

        when DO_RESET =>
          -- the operands are cleared in this state
          next_state <= INPUT_OP1;
      end case;
    end if;
  end process;

  -- sends the keytrigger of a number key to operand 1 or operand 2
  demux_process: process (keytrigger, keyevent, state)
  begin
    trigger1 <= '0';
    trigger2 <= '0';
    if keyevent = KEY_NUM then
      case state is
        when INPUT_OP1 =>
          trigger1 <= keytrigger;
        when INPUT_OP2 =>
          trigger2 <= keytrigger;
        when others =>
          null;
      end case;
    end if;
  end process;

  -- the operands are cleared by the reset and by the state DO_RESET
  sr_reset <= reset or clear;

  u_op1: entity work.dec_shift_reg
    generic map (N => 8)
    port map (sys_clk => sys_clk, digit => keydigit, trigger => trigger1, reset => sr_reset,
              max => max_val, Q => operand1);

  u_op2: entity work.dec_shift_reg
    generic map (N => 8)
    port map (sys_clk => sys_clk, digit => keydigit, trigger => trigger2, reset => sr_reset,
              max => max_val, Q => operand2);

  u_arith: entity work.arithmetic_unit(behav)
    port map (op1 => operand1, op2 => operand2, operator => operator, result => result, negative => negative, div_error => div_error);
  op1 <= operand1;
  op2 <= operand2;

  show_result <= '1' when state = FINISHED else '0';
end behav;



