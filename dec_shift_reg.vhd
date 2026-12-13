library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

-- decimal shift register: every trigger adds the digit at the right end of the number
-- new number = old number * 10 + digit
-- the digit is ignored if it is bigger than 9 or if the new number would be bigger than max
entity dec_shift_reg is
    generic (N : integer := 16);
    port(
        sys_clk : in std_logic; -- system clock
        digit : in std_logic_vector(3 downto 0); -- typed digit
        trigger : in std_logic; -- one clock tick long, takes the digit
        reset : in std_logic; -- sets the number to 0
        max : in std_logic_vector(N - 1 downto 0); -- biggest allowed number
        Q : out std_logic_vector(N - 1 downto 0)); -- the typed number
end entity dec_shift_reg;

architecture behav of dec_shift_reg is
    signal q_reg : std_logic_vector(N - 1 downto 0); -- output of the register
    signal d_next : std_logic_vector(N - 1 downto 0); -- next value for the register
    signal new_val : integer; -- old number * 10 + digit
begin
    -- shift the number one decimal place to the left and add the digit
    new_val <= conv_integer(unsigned(q_reg)) * 10 + conv_integer(unsigned(digit));

    -- take the new number only if the digit is 0 to 9 and the number is not bigger than max
    -- otherwise keep the old number
    d_next <= conv_std_logic_vector(new_val, N)
                  when (conv_integer(unsigned(digit)) <= 9
                        and new_val <= conv_integer(unsigned(max)))
              else q_reg;

    -- register from task 2, takes d_next when trigger is 1
    u_reg: entity work.reg(behav)
        generic map (WIDTH => N)
        port map (D => d_next,
                  clk => sys_clk,
                  enable => trigger,
                  reset => reset,
                  Q => q_reg);

    -- the output is the content of the register
    Q <= q_reg;
end architecture behav;








