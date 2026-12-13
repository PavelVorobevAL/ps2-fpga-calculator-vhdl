library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

-- 8-bit number to two decimal digits for two 7-segment displays
-- only the last two digits are shown (0 to 99)
entity dec8_to_7seg is
    port(
        dec : in std_logic_vector(7 downto 0); -- 8-bit number
        seg_h : out std_logic_vector(6 downto 0); -- tens digit, 1 = on
        seg_l : out std_logic_vector(6 downto 0)); -- ones digit, 1 = on
end entity dec8_to_7seg;

architecture behav of dec8_to_7seg is
    signal bcd_h : std_logic_vector(3 downto 0); -- tens digit
    signal bcd_l : std_logic_vector(3 downto 0); -- ones digit
begin
    -- ones = number mod 10, tens = (number / 10) mod 10
    bcd_l <= conv_std_logic_vector(conv_integer(unsigned(dec)) mod 10, 4);
    bcd_h <= conv_std_logic_vector((conv_integer(unsigned(dec)) / 10) mod 10, 4);

    -- decoder for the tens digit
    u_h: entity work.bcd_to_7seg(behav)
        port map (bcd => bcd_h,
                  seg => seg_h);

    -- decoder for the ones digit
    u_l: entity work.bcd_to_7seg(behav)
        port map (bcd => bcd_l,
                  seg => seg_l);
end architecture behav;





