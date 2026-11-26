library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.ALL;
--use IEEE.STD_LOGIC_UNSIGNED_ALL;


entity transmitter is

	generic
		(
		CLKFREQ_C      : integer := 100_000_000;
		BAUDRATE_C      : integer := 115_200;
		STOPBIT_C       : integer := 1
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
end transmitter;

architecture Behavioral of transmitter is

constant bittimerlim_c  : integer := CLKFREQ_C / BAUDRATE_C;			-- 1 boud'da kaç clk cycle var 
constant stopbitlim_c : integer := (CLKFREQ_C / BAUDRATE_C)*STOPBIT_C;	-- stop bitte ne kadar bekleyeceğiz.

type states is (S_IDLE, S_START, S_DATA, S_STOP);
signal state : states ;

signal bitcntr  : integer range 0 to 7         ;						-- data aktarımı sırasında 8 bit sayar
signal shreg    : std_logic_vector(7 downto 0) ;						-- inputu içeri bufferladığımız register.
signal bittimer : integer range 0 to bittimerlim_c ;					-- 1 boud genişliği sayar
signal busy 	: std_logic;

begin

BUSY_o <= busy;

P_MAIN : process(CLK_i) begin
	if(rising_edge(CLK_i)) then
		if (RST_i = '1') then 
			state			<= S_IDLE;
			bitcntr			<= 0;
			bittimer		<= 0;
			shreg			<= (others => '0');
			TX_o			<= '1';
			TX_DONE_TICK_o	<= '0';
			busy			<= '1';
			
		
		else 
		case state is
			
				when S_IDLE     =>				-- bekleme modu tx=1
				
					TX_o			<= '1';
					TX_DONE_TICK_o	<= '0';
					bitcntr			<= 0;
					busy			<= '0';
					
					if (TX_START_i = '1') then
						
						state		<= S_START;
						TX_o        <= '0';
						shreg		<= DIN_i;
						busy <= '1';
					end if;
					
				when S_START    =>				--tx_start geldiğinde bu state e geçer 1 boud kadar bekler
					
					if (bittimer = bittimerlim_c-1) then
						state    <= S_DATA;
						TX_o     <= shreg(0);
						shreg(7) <= shreg(0);
						shreg(6 downto 0) <= shreg (7 downto 1);
						bittimer <= 0;
						busy <= '1';
					
					else 
						bittimer <= bittimer + 1;
					end if;
					
					
				when S_DATA     =>				-- 8 bit data aktarımı yapar her seferinde DIN_i nin 0. biti shreg e taşınır oradan da iletilir shreg Left Shift yapılır 

					
					if (bitcntr = 7) then
						if(bittimer = bittimerlim_c-1) then
							TX_o        <= '1';
							state       <= S_STOP;
							bittimer    <= 0;
							bitcntr     <= 0;
							busy <= '1';
						else 
							bittimer     <= bittimer + 1;
						end if;
					
					else 
					
						if (bittimer = bittimerlim_c-1) then
						TX_o              <= shreg(0);
						shreg(7)          <= shreg(0);
						shreg(6 downto 0) <= shreg (7 downto 1);
						bitcntr           <= bitcntr + 1;
						bittimer          <= 0;
					
					else 
						bittimer <= bittimer + 1;
					end if;
				end if;
			
			
				when S_STOP     =>				-- stop biti gelince 1 boud kadar beklenir. Idle a geçer tx done tick i 1 yapar.
					
					if (bittimer = stopbitlim_c-1) then
						state           <= S_IDLE;
						TX_o            <= '1';
						TX_DONE_TICK_o  <= '1';
						bittimer        <= 0;
						busy			<= '0';
					else
					bittimer    <= bittimer + 1;
					end if;

				
			end case;  
		end if;
	

		
	end if;
end process;


end Behavioral;