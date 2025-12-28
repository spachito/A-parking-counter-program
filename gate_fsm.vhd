library ieee;
use ieee.std_logic_1164.all;
entity gate_fsm is
    port(
        clk      : in  std_logic; --to roloi
        sensors  : in  std_logic_vector(1 downto 0); --
        car_in   : out std_logic;
        car_out  : out std_logic
    );
end entity;
architecture rtl of gate_fsm is
    type state_type is (idle, entry_10, entry_11, entry_01, exit_01, exit_11, exit_10); --enumerated type 
    signal state : state_type := idle; --jekiname apo ti katastasi idle 
begin
    process(clk)
    begin
        if rising_edge(clk) then
            car_in  <= '0'; 
            car_out <= '0';
            case state is
                when idle =>
                    if sensors = "10" then state <= entry_10; --an sensor=10 tote protos aistthitiras energos
                    elsif sensors = "01" then state <= exit_01; --an sensor=01 tote deyteros aisthitiras energos
                    end if;
                when entry_10 => --otan 1os aisthitiras energos
                    if sensors = "11" then state <= entry_11; --kai oi 2 tora energoi
                    elsif sensors = "00" then state <= idle; --tora tipota kanenas energos
                    end if;
                when entry_11 => --otan kai oi 2 energoi
                    if sensors = "01" then state <= entry_01; --2os anoixtos
                    elsif sensors = "00" then state <= idle; --kai oi 2 kleistoi
                    end if;
                when entry_01 => --otan 2os energos
                    if sensors = "00" then car_in <= '1'; state <= idle; --mpike aytokinito
                end if;
                when exit_01 => --2os aisthitiras energos
                    if sensors = "11" then state <= exit_11; --kai oi 2 energoi
                    elsif sensors = "00" then state <= idle; --akiro
                    end if;
                when exit_11 => --kai oi 2 energoi
                    if sensors = "10" then state <= exit_10; --protos energos
                    elsif sensors = "00" then state <= idle; --akirosi
                    end if;
                when exit_10 => --1os energos
                    if sensors = "00" then car_out <= '1'; state <= idle; --bgike aytokinito
                end if;
            end case;
        end if;
    end process;
end architecture;
