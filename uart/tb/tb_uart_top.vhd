library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity tb_uart_top is
	generic
	(
		CLKFREQ_C      : integer := 100_000_000;	
		BAUDRATE_C     : integer := 10_000_000		
	);
end tb_uart_top;

architecture Behavioral of tb_uart_top is

component uart_top is
	generic
	(
		CLKFREQ_C      : integer;
		BAUDRATE_C     : integer
	);
	port
	(
		CLK_i		: in std_logic;
		RST_i		: in std_logic;
		TX_o		: out std_logic
	);
end component;

-- messageGenerator'daki mesajin aynisi: "emin "
type array_t is array (natural range <>) of std_logic_vector(7 downto 0);
constant message_c	: array_t(0 to 4) := 
	(
	 x"65", 
	 x"6D", 
	 x"69", 
	 x"6E", 
	 x"20"
	);

constant clkperiod_c	: time    := 10 ns;
constant bittime_c		: time    := clkperiod_c * (CLKFREQ_C/BAUDRATE_C);
constant rsttime_c		: time    := 5 us;		-- MMCM kilitlenene kadar reset basili kalsin
constant framenum_c		: integer := 10;		-- mesaji 2 kez tam dinle
constant timeout_c		: time    := 50 us;		-- bu surede bitmezse bir sey takildi demektir

signal clk				: std_logic := '0';
signal reset			: std_logic := '1';
signal tx				: std_logic;

signal expected_s		: std_logic_vector(7 downto 0);	-- dalgada gormek icin
signal got_s			: std_logic_vector(7 downto 0);	-- dalgada gormek icin
signal frame_cnt		: integer := 0;
signal error_cnt		: integer := 0;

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
	reset	<= '1';
	wait for rsttime_c;
	reset	<= '0';

	-- framenum_c kadar byte gelene kadar bekle, ama sonsuza kadar degil
	wait until frame_cnt = framenum_c for timeout_c;

	assert frame_cnt = framenum_c
	report "TIMEOUT: beklenen sayida byte gelmedi, frame_cnt = " & integer'image(frame_cnt)
	severity error;

	report "Kontrol edilen byte: " & integer'image(frame_cnt) & ", hata: " & integer'image(error_cnt);

	assert false
	report "SIM DONE"
	severity failure;
end process P_STIMULI;

-- TX hattini tb_tx'teki gibi coz, gelen byte'i mesajdaki sirayla karsilastir
P_CHECK : process
	variable index_v	: integer range 0 to 4 := 0;
	variable got_v		: std_logic_vector(7 downto 0);
begin
	wait until falling_edge(tx);	-- start biti basladi
	wait for bittime_c/2;			-- start bitinin ortasi

	assert tx = '0'
	report "start biti 0 degil"
	severity error;

	for i in 0 to 7 loop
		wait for bittime_c;
		got_v(i) := tx;
	end loop;

	wait for bittime_c;				-- stop bitinin ortasi

	assert tx = '1'
	report "stop biti 1 degil"
	severity error;

	expected_s	<= message_c(index_v);
	got_s		<= got_v;

	if got_v /= message_c(index_v) then
		error_cnt	<= error_cnt + 1;
		report "veri uyusmuyor, byte no: " & integer'image(frame_cnt) severity error;
	end if;

	frame_cnt	<= frame_cnt + 1;

	if index_v = 4 then
		index_v := 0;
	else
		index_v := index_v + 1;
	end if;
end process P_CHECK;

DUT : uart_top
generic map (
	CLKFREQ_C      => CLKFREQ_C,
	BAUDRATE_C     => BAUDRATE_C
)
port map (
	CLK_i		=> clk,
	RST_i		=> reset,
	TX_o		=> tx
);

end Behavioral;
