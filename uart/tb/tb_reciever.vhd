library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_reciever is
generic (
CLKFREQ_C		: integer := 100_000_000;
BAUDRATE_C		: integer := 1000000
);
end tb_reciever;

architecture Behavioral of tb_reciever is

component reciever is
	generic 
	(
		CLKFREQ_C		: integer := 100_000_000;
		BAUDRATE_C		: integer := 115_200
	);
	port 
	(
		CLK_i				: in std_logic;
		RX_i			: in std_logic;
		DOUT_o			: out std_logic_vector (7 downto 0);
		RX_DONE_TICK_o	: out std_logic
	);
end component;

signal clk				: std_logic := '0';
signal rx				: std_logic := '1';
signal dout				: std_logic_vector (7 downto 0);
signal rx_done_tick		: std_logic;

constant clkperiod_c	: time := 10 ns;
constant baud115200_c	: time := 1 us;
constant hex43_c		: std_logic_vector (9 downto 0) := '1' & x"43" & '0';
constant hexA5_c		: std_logic_vector (9 downto 0) := '1' & x"A5" & '0';

begin

P_CLKGEN : process
begin
	clk	<= '0';
	wait for clkperiod_c/2;
	clk	<= '1';
	wait for clkperiod_c/2;
end process P_CLKGEN;

P_STIMULI : process 
begin
	wait for clkperiod_c*10;

	for i in 0 to 9 loop
		rx_i <= c_hex43(i);
		wait for baud115200_c;
	end loop;

	wait for 10 us;

	for i in 0 to 9 loop
		rx_i <= c_hexA5(i);
		wait for baud115200_c;
	end loop; 

	wait for 10 us;

	assert false
	report "SIM DONE"
	severity failure;

end process P_STIMULI;

DUT : reciever
generic map(
    CLKFREQ_C		=> CLKFREQ_C,
    BAUDRATE_C		=> BAUDRATE_C
)
port map(
    CLK				=> clk,
    RX_i			=> rx,
    DOUT_o			=> dout,
    RX_DONE_TICK_o	=> rx_done_tick
);

end Behavioral;