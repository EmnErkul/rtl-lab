library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity messageGenerator is
	Port
	(
		CLK_i		: in std_logic;
		RST_i		: in std_logic;
		DONE_i		: in std_logic;
		BUSY_i		: in std_logic;
		DATA_o		: out std_logic_vector(7 downto 0);
		START_o		: out std_logic
	);
end entity;

architecture rtl of messageGenerator is
	type array_t is array (natural range <>) of std_logic_vector(7 downto 0);
	
	type state_t is (S_IDLE, S_SEND, S_WAIT);
	signal state : state_t;
	constant char_indexlim_c	: integer := 5;
	signal char_index			: integer range 0 to char_indexlim_c-1;
	signal data_reg				: std_logic_vector(7 downto 0);
	
	
	
		
	constant message_c : array_t(0 to char_indexlim_c-1) :=
	(
		x"65",
		x"6D",
		x"69",
		x"6E",
		x"20"
	);
begin 
DATA_o <= data_reg;	
	
    process (CLK_i) begin
        if rising_edge(CLK_i) then
            START_o <= '0';				
            
            if RST_i = '1' then
                char_index		<= 0;
                data_reg		<= (others => '0');
                state			<= S_IDLE;
                
                
            
            else 
				case state is 
						
					when S_IDLE 	=>
						if (BUSY_i='0') then
							state <= S_SEND;
						end if;
				
								
					when S_SEND 	=>
					if (BUSY_i='1') then 
						state <= S_IDLE;
					else 
						data_reg	<= message_c(char_index);
						START_o		<= '1';
						state		<=S_WAIT;
						if char_index = char_indexlim_c-1 then
							char_index <= 0;
						else 
							char_index <= char_index +1;
						end if;
					end if;
				
						
					when S_WAIT 	=>
					if (BUSY_i='1') then 
						state <= S_IDLE;
					else 
						if DONE_i = '1' then
							state <=S_IDLE;
						end if;
					end if;
				end case;
			end if;
		end if;
	end process;
end architecture;				
			-- eski topology	
			-- elsif send_next = '1' and BUSY_i = '0' then
				-- data_reg	<= message_c(char_index);
				-- START_o		<= '1';
				
				
			-- elsif DONE_i = '1' then
				-- if char_index = 4 then
					-- char_index <= 0;
				-- else 
					-- char_index <= char_index + 1;
				-- end if;
				
			
