library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.globals.all;

entity arithmetic_unit_tb is
end arithmetic_unit_tb;

architecture behav of arithmetic_unit_tb is
  signal op1 : std_logic_vector(7 downto 0) := (others => '0');
  signal op2 : std_logic_vector(7 downto 0) := (others => '0');
  signal operator : operator_type := ADD;
  signal result : std_logic_vector(15 downto 0);
  signal negative : std_logic;
begin

  uut: entity work.arithmetic_unit(behav)
    port map (op1 => op1, op2 => op2, operator => operator, result => result, negative => negative);

  stimulus: process
    -- sets the operands and the operator, then waits 100 ns
    procedure calc(a : in integer; b : in integer; o : in operator_type) is
    begin
      op1 <= std_logic_vector(to_unsigned(a, 8));
      op2 <= std_logic_vector(to_unsigned(b, 8));
      operator <= o;
      wait for 100 ns;
    end procedure;
  begin
    wait for 100 ns;

    -- addition
    calc(12, 34, ADD); -- result 46, negative 0
    calc(99, 99, ADD); -- result 198, negative 0
    calc(0, 0, ADD);   -- result 0, negative 0

    -- subtraction
    calc(50, 8, SUB);  -- result 42, negative 0
    calc(8, 50, SUB);  -- result 42, negative 1 (8 - 50 is -42)
    calc(5, 5, SUB);   -- result 0, negative 0
    calc(1, 99, SUB);  -- result 98, negative 1 (1 - 99 is -98)

    -- multiplication
    calc(12, 3, MUL);  -- result 36, negative 0
    calc(99, 99, MUL); -- result 9801, negative 0
    calc(0, 57, MUL);  -- result 0, negative 0

    -- division, only the whole part of the result
    calc(99, 2, DIV);  -- result 49, negative 0
    calc(7, 7, DIV);   -- result 1, negative 0
    calc(5, 9, DIV);   -- result 0, negative 0
    calc(7, 0, DIV);   -- division by 0, result 0, negative 0

    wait;
  end process;

end behav;




