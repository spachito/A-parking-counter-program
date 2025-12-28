library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_parking_counter_scenario2 is
end entity;

architecture tb of tb_parking_counter_scenario2 is

    signal clk       : std_logic := '0';
    signal we        : std_logic := '0';
    signal din       : std_logic_vector(3 downto 0) := (others => '0');
    signal A         : std_logic_vector(1 downto 0) := "00";
    signal B         : std_logic_vector(1 downto 0) := "00";
    signal PARKFREE  : std_logic_vector(3 downto 0);
    signal EMPTY     : std_logic;
    signal FULL      : std_logic;

    constant period : time := 10 ns;

begin

    -- Clock
    clk <= not clk after period/2;

    -- DUT
    dut : entity work.parking_counter_top
        port map (
            clk      => clk,
            we       => we,
            din      => din,
            A        => A,
            B        => B,
            PARKFREE => PARKFREE,
            EMPTY    => EMPTY,
            FULL     => FULL
        );

    stim_proc : process
    begin
        ------------------------------------------------------------
        
        ------------------------------------------------------------
        din <= "0100";
        we  <= '1';
        wait for period;
        we  <= '0';
        wait for period;

        assert PARKFREE = "0100"
        report "Wrong initial PARKFREE"
        severity error;

        ------------------------------------------------------------
        
        ------------------------------------------------------------
        A <= "10"; B <= "01"; wait for period;
        A <= "11"; B <= "11"; wait for period;
        A <= "01"; B <= "10"; wait for period;
        A <= "00"; B <= "00"; wait for period;

        wait for period;

        assert PARKFREE = "0100"
        report "Simultaneous entry/exit failed"
        severity error;

        ------------------------------------------------------------
        
        ------------------------------------------------------------
        wait for 5*period;

        assert false
        report "End of simulation (scenario 2)"
        severity failure;

    end process;

end architecture;