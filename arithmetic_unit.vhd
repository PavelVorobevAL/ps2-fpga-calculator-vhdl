library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.globals.all;

entity arithmetic_unit is
  port (
    op1 : in std_logic_vector(7 downto 0);
    op2 : in std_logic_vector(7 downto 0);
    operator : in operator_type;
    result : out std_logic_vector(15 downto 0);
    negative : out std_logic;
    div_error : out std_logic
  );
end arithmetic_unit;

architecture behav of arithmetic_unit is
  signal a, b : unsigned(7 downto 0); -- the operands as numbers
begin
  a <= unsigned(op1);
  b <= unsigned(op2);

  -- calculates the result for the chosen operator
  calc_process: process (a, b, operator)
  begin
    -- by default the result is 0
    result <= (others => '0');
    negative <= '0';
    div_error <= '0';

    case operator is
      when ADD =>
        result <= std_logic_vector(resize(a, 16) + resize(b, 16));

      when SUB =>
        if a >= b then
          result <= std_logic_vector(resize(a - b, 16));
        else
          -- op1 is smaller, the result is negative
          -- we give the size of the result and set negative
          result <= std_logic_vector(resize(b - a, 16));
          negative <= '1';
        end if;

      when MUL =>
        -- 8 bit times 8 bit gives 16 bit
        result <= std_logic_vector(a * b);

      when DIV =>
        -- division by 0 is not possible, the result is 0 and div_error is set
        if b /= 0 then
          result <= std_logic_vector(resize(a / b, 16));
        else
          div_error <= '1';
        end if;
    end case;
  end process;

end behav;


