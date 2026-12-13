library ieee;
use ieee.std_logic_1164.all;

-- register, to store a number
entity reg is
    generic (WIDTH : integer := 8); -- number of bits
    port(
        D: in std_logic_vector(WIDTH - 1 downto 0); -- input num
	clk, enable, reset: in std_logic;
        Q: out std_logic_vector(WIDTH - 1 downto 0)); -- number stored
end entity reg;

architecture behav of reg is
begin
    store: process (clk, reset) is -- keeps D when the clock rises and enable is 1
    begin
	if reset = '1' then
	    Q <= (others => '0'); -- all bits of Q to 0
        elsif rising_edge(clk) then
	    if enable = '1' then
		Q <= D; -- copy D into Q
	    end if;
	end if;
    end process;
end architecture behav;
