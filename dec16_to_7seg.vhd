library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

-- 16-bit number to four decimal digits for four 7-segment displays
-- only the last four digits are shown (0 to 9999)
entity dec16_to_7seg is
    port(
        dec : in std_logic_vector(15 downto 0); -- 16-bit number
        seg_h_h : out std_logic_vector(6 downto 0); -- thousands digit, 1 = on
        seg_h_l : out std_logic_vector(6 downto 0); -- hundreds digit, 1 = on
        seg_l_h : out std_logic_vector(6 downto 0); -- tens digit, 1 = on
        seg_l_l : out std_logic_vector(6 downto 0)); -- ones digit, 1 = on
end entity dec16_to_7seg;

architecture behav of dec16_to_7seg is
    signal dec_h : std_logic_vector(7 downto 0); -- left two digits as a number
    signal dec_l : std_logic_vector(7 downto 0); -- right two digits as a number
begin
    -- split the number in two parts with two digits each
    dec_h <= conv_std_logic_vector((conv_integer(unsigned(dec)) / 100) mod 100, 8);
    dec_l <= conv_std_logic_vector(conv_integer(unsigned(dec)) mod 100, 8);

    -- left two digits
    u_high: entity work.dec8_to_7seg(behav)
        port map (dec => dec_h,
                  seg_h => seg_h_h,
                  seg_l => seg_h_l);

    -- right two digits
    u_low: entity work.dec8_to_7seg(behav)
        port map (dec => dec_l,
                  seg_h => seg_l_h,
                  seg_l => seg_l_l);
end architecture behav;








