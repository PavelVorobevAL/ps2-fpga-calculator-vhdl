library ieee;
use ieee.std_logic_1164.all;

-- decoder: BCD digit to the 7 segments
-- here 1 = segment on, seg(0) is a and seg(6) is g
entity bcd_to_7seg is
    port(
        bcd : in std_logic_vector(3 downto 0); -- the digit
        seg : out std_logic_vector(6 downto 0)); -- segments g f e d c b a
end entity bcd_to_7seg;

architecture behav of bcd_to_7seg is
begin
    -- one pattern for each digit
    -- the slide example has "0000110" for 0010, but that is a 1, so we made our own table
    with bcd select
        seg <= "0111111" when "0000", -- 0
               "0000110" when "0001", -- 1
               "1011011" when "0010", -- 2
               "1001111" when "0011", -- 3
               "1100110" when "0100", -- 4
               "1101101" when "0101", -- 5
               "1111101" when "0110", -- 6
               "0000111" when "0111", -- 7
               "1111111" when "1000", -- 8
               "1101111" when "1001", -- 9
               "0000000" when others; -- not a digit, display stays off
end architecture behav;
