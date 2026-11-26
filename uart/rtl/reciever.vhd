library IEEE;
use IEEE.STD_LOGIC_1164.ALL;



entity reciever is
generic
(
	CLKFREQ_C       : integer := 100_000_000;
	BAUDRATE_C      : integer := 115_200
);

port
(
	CLK_i			: in std_logic;
	RX_i            : in std_logic;
	RST_i			: in std_logic;
	DOUT_o          : out std_logic_vector(7 downto 0);
	RX_DONE_TICK_o  : out std_logic
);
end reciever;

architecture Behavioral of reciever is

constant bittimerlim_c  : integer := CLKFREQ_C / BAUDRATE_C; -- 1 boud'da kaç clk cycle var 

type states is (S_IDLE, S_START, S_DATA, S_STOP);
signal state : states;

signal bitcntr  : integer range 0 to 7   := 0; 						-- data aktarımı sırasında 8 bit sayar
signal bittimer : integer range 0 to bittimerlim_c   := 0;			-- 1 boud genişliği sayar
signal shreg    : std_logic_vector (7 downto 0) := (others => '0');	-- inputu içeri bufferladığımız register.
signal rx_done_tick : std_logic;									-- kontrol sinyali

begin

DOUT_o <= shreg;
RX_DONE_TICK_o <= rx_done_tick;
 
P_MAIN : process (CLK_i) begin

	if (rising_edge(CLK_i)) then
		if (RST_i = '1') then
			state			<= S_IDLE;
			bitcntr			<= 0;
			bittimer		<= 0;
			shreg			<= (others => '0');
			rx_done_tick	<= '0';
		else 
		
			case state is 
		
				when S_IDLE => 			-- bekleme modu rx=1 dir
					rx_done_tick <= '0';
					bitcntr        <= 0;
					if (rx_i = '0') then
						state <= S_START;
					  
					end if;

				when S_START => 	-- start biti geldiğinde half baud bekler sonra örneklem almak için data stateine geçer.
					 if(bittimer = bittimerlim_c/2 -1) then
						state      <= S_DATA;
						bittimer   <= 0;
					 else
						bittimer   <= bittimer +1;
					 end if;
					 
				when S_DATA => 		-- her baud genişlikte 1 örneklem alır start statinde half boud gecikmeli başladığımız için her örneklem bitin ortasına gelir. 
					if (bittimer = bittimerlim_c - 1) then
						if (bitcntr = 7) then 			-- 8 bit aktarım tamamlandıktan sonra stop stateine geçer. 
								state      <= S_STOP;
								bitcntr    <= 0;
							 else
								bitcntr    <= bitcntr +1;
						end if;
						 shreg(7)          <= rx_i;
						 shreg(6 downto 0) <= shreg(7 downto 1);
						 bittimer          <= 0;
								
					else 
						 bittimer          <= bittimer +1 ;
					end if;
					
					
				when S_STOP => 			--stop biti boyunca bekler sonra idle a geçer
					if (bittimer = bittimerlim_c-1) then 
						state <= S_IDLE;
						bittimer <= 0;
						rx_done_tick <= '1';
					else 
						bittimer <= bittimer +1;
					end if;
						
			end case;
			
		end if;
		
	end if;

end process P_MAIN;

end Behavioral;