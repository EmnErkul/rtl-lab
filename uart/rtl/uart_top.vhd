library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_top is
	generic
	(
		CLKFREQ_C      : integer := 100_000_000;
		BAUDRATE_C      : integer := 115_200
	);
	port
	(
	CLK_i		: in std_logic;
	RST_i		: in std_logic;
	TX_o		: out std_logic
	);
end entity uart_top;

architecture behavioral of uart_top is
------------------------------------------------------------------------------------

 component transmitter is

	generic
		(
		CLKFREQ_C      : integer := 100_000_000;
		BAUDRATE_C      : integer := 115_200;
		STOPBIT_C       : integer := 2
		);
	Port 
		(
		CLK_i             : in std_logic;
		DIN_i           : in std_logic_vector(7 downto 0);
		TX_START_i      : in std_logic;
		RST_i			: in std_logic;
		TX_o            : out std_logic;
		TX_DONE_TICK_o  : out std_logic;
		BUSY_o			: out std_logic
		);
end component;
--! Component Declaration for messageGenerator
component messageGenerator is
	Port
	(
		CLK_i		: in std_logic;
		RST_i		: in std_logic;
		DONE_i		: in std_logic;
		BUSY_i		: in std_logic;
		DATA_o		: out std_logic_vector(7 downto 0);
		START_o		: out std_logic
	);
end component;

signal tx_data		: std_logic_vector(7 downto 0);
signal tx_start		: std_logic;
signal tx_busy		: std_logic;
signal tx_done		: std_logic;

component clk_wiz_0 is
  Port ( 
    clk_out1 : out STD_LOGIC;
    locked : out STD_LOGIC;
    clk_in1 : in STD_LOGIC
  );
end component;

signal clk      : std_logic;
signal locked   : std_logic;

Component resetController is
    Port 
    (
        CLK_i   : in std_logic;
        RST_i   : in std_logic;
        LOCKED  : in std_logic;
        RST_o   : out std_logic
    );
end component;

signal reset    : std_logic;

begin

------------------------------------------------------------------------------------
--! Component INSTANTIATION for messageGenerator
messageGenerator_INST : messageGenerator
		port map 
		(
			CLK_i		=> clk,
			RST_i	    => reset,
			DONE_i      => tx_done,
			BUSY_i      => tx_busy,
			DATA_o      => tx_data,
			START_o     => tx_start
		);
		
i_transmitter : transmitter
		generic map
		(
			CLKFREQ_C		=> CLKFREQ_C,
			BAUDRATE_C      => BAUDRATE_C,
			STOPBIT_C       => 1
		)
		
		port map
		(
			CLK_i           => clk,	
			DIN_i           => tx_data,
			TX_START_i      => tx_start,
			RST_i			=> reset,
			TX_o            => TX_o,	
			TX_DONE_TICK_o  => tx_done,
			BUSY_o			=> tx_busy
		);
		
i_clk_wiz_0 : clk_wiz_0
        port map 
        ( 
            clk_out1    => clk,
            locked      => locked,
            clk_in1     => CLK_i
        );
        
i_resetController : resetController
        port map 
        ( 
             CLK_i       => clk,
             RST_i       => RST_i,
             LOCKED      => locked,
             RST_o       => reset
        );
        
------------------------------------------------------------------------------------
end architecture;

