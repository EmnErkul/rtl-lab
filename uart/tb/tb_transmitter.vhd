-----------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity tb_transmitter is
	generic
	(
		CLKFREQ_C      : integer := 100_000_000;
		BAUDRATE_C     : integer := 10_000_000;
		STOPBIT_C      : integer := 2
	);
end tb_transmitter;

architecture Behavioral of tb_transmitter is

component transmitter is
	generic
	(
		CLKFREQ_C     	: integer; 
		BAUDRATE_C      : integer;
		STOPBIT_C       : integer
	);
	Port
	(
		CLK_i           : in std_logic;
		DIN_i           : in std_logic_vector(7 downto 0);
		TX_START_i      : in std_logic;
		RST_i			: in std_logic;
		TX_o            : out std_logic;
		TX_DONE_TICK_o  : out std_logic;
		BUSY_o			: out std_logic
	 );
end component;

signal clk				: std_logic := '0';
signal din				: std_logic_vector(7 downto 0) := (others => '0');
signal tx_start			: std_logic := '0';
signal reset			: std_logic;
signal tx				: std_logic;
signal tx_done_tick		: std_logic;
signal busy				: std_logic;
signal expected_s		: std_logic_vector(7 downto 0);
signal got_s			: std_logic_vector(7 downto 0);

constant clkperiod_c	: time := 10ns;
constant bittime_c		: time := clkperiod_c * (CLKFREQ_C/BAUDRATE_C);
begin


 P_CLKGEN : process 

 begin
	 clk    <= '0';
	 wait for clkperiod_c/2;
	 clk    <= '1';
	 wait for clkperiod_c/2;
 end process P_CLKGEN;
 
P_STIMULI : process 
begin 
	din         <= x"00";     
	tx_start    <= '0';
	reset		<= '1'; 
	wait for bittime_c;

	din          <= x"51";
	reset		 <= '0';
	tx_start     <= '1';
	wait for clkperiod_c;
	tx_start     <= '0';

	wait for bittime_c*11;

	din          <= x"A3";
	tx_start     <= '1';
	wait for clkperiod_c;
	tx_start     <= '0';

	wait until (rising_edge(tx_done_tick));

	wait for 1 us;

	assert false
	report "SIM DONE"
	severity failure;


end process P_STIMULI;

P_CHECK	: process
	variable expected_v		: std_logic_vector(7 downto 0);
	variable got_v			: std_logic_vector(7 downto 0);

	
begin
	wait until rising_edge(clk) and tx_start= '1'; 			-- wait for (sure olması gerekir) eger kosul bekliyorsak wait until olmali
	expected_v	:= din;
	expected_s	<= expected_v;
	
	wait until falling_edge(tx);	--start biti baslayana kadar bekle
	
	wait for bittime_c/2;		-- ornekleme icin half period bekle
	
	assert tx = '0'
	report "start biti 0 degil" 
	severity error;

	for i in 0 to 7 loop
		wait for bittime_c ;
		got_v(i) :=tx ;
	end loop;
	got_s		<= got_v;	
	
	wait for bittime_c;
	
	assert got_v = expected_v
	report "veri uyusmuyor"
	severity error;
end process P_CHECK;

DUT : transmitter 
generic map (
CLKFREQ_C      => CLKFREQ_C,
BAUDRATE_C     => BAUDRATE_C,
STOPBIT_C      => STOPBIT_C 
)
Port map (
  CLK_i          => clk,
  DIN_i          => din,
  TX_START_i     => tx_start,
  RST_i			 => reset,
  TX_o           => tx,
  TX_DONE_TICK_o => tx_done_tick,
  BUSY_o		 => busy
 );

end Behavioral;