library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity resetController is
    Port 
    (
        CLK_i   : in std_logic;
        RST_i   : in std_logic;
        LOCKED  : in std_logic;
        RST_o   : out std_logic
    );
end resetController;

architecture Behavioral of resetController is

constant FF_num_c       : integer :=2; -- parametrik hale getirecegim sistemi ayaga kaldirdiktan sonra

-- signal rst_phase       : std_logic_vector(FF_num_c-1 downto 0);
signal rst_phase1       : std_logic;
signal rst_phase2       : std_logic;



begin
RST_o	<= rst_phase2;
process(CLK_i) begin 
    if rising_edge(CLK_i) then
        -- rst_phase(0)  <= RST_i;
       rst_phase1  <= RST_i;
       rst_phase2  <= rst_phase1;
        
    end if;
end process;
end Behavioral;
