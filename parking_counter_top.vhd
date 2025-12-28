library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity parking_counter_top is
    port(
        clk      : in  std_logic; 
        we       : in  std_logic;
        din      : in  std_logic_vector(3 downto 0); 
        A        : in  std_logic_vector(1 downto 0);
        B        : in  std_logic_vector(1 downto 0);
        PARKFREE : out std_logic_vector(3 downto 0);
        EMPTY    : out std_logic;
        FULL     : out std_logic
    );
end entity;
architecture rtl of parking_counter_top is
    signal car_in_A, car_out_A : std_logic := '0';
    signal car_in_B, car_out_B : std_logic := '0';
    signal park_total : integer range 0 to 15 := 0; 
    signal park_free  : integer range 0 to 15 := 0;
begin
    gateA: entity work.gate_fsm port map(clk, A, car_in_A, car_out_A); --instatiation
    gateB: entity work.gate_fsm port map(clk, B, car_in_B, car_out_B); --instatiation
    process(clk)
        variable delta : integer range -2 to 2; 
        variable newv  : integer; --parkfree
    begin
        if rising_edge(clk) then
            if we='1' then
                park_total <= to_integer(unsigned(din)); --grafoume parktotal to din
                park_free  <= to_integer(unsigned(din)); --kai parking adeio
            else
                delta := 0;
                if car_in_A='1' then delta:=delta-1; end if; --eisodos amajiou stin A
                if car_out_A='1' then delta:=delta+1; end if; --ejodos amajiou sthn A
                if car_in_B='1' then delta:=delta-1; end if; --eisodos amajiou sti B
                if car_out_B='1' then delta:=delta+1; end if; --ejodos amajiou sti B
                newv := park_free + delta; 
                if newv < 0 then park_free <= 0; 
                elsif newv > park_total then park_free <= park_total;
                else park_free <= newv;
                end if;
            end if;
        end if;
    end process;
    PARKFREE <= std_logic_vector(to_unsigned(park_free, 4));
    EMPTY <= '1' when park_free = park_total else '0';
    FULL  <= '1' when park_free = 0 else '0';
end architecture;
