library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_parking_counter_edgecases is
end entity;

architecture tb of tb_parking_counter_edgecases is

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
   
        din <= "0001";
        we  <= '1';
        wait for period;
        we  <= '0';
        wait for period;

        assert EMPTY = '1'
        report "EMPTY should be 1 initially"
        severity error;

   
        B <= "01"; wait for period;
        B <= "11"; wait for period;
        B <= "10"; wait for period;
        B <= "00"; wait for period;

        wait for period;

        assert PARKFREE = "0001"
        report "Exit from empty parking affected PARKFREE"
        severity error;

      
        A <= "10"; wait for period;
        A <= "11"; wait for period;
        A <= "01"; wait for period;
        A <= "00"; wait for period;

        wait for period;

        assert FULL = '1'
        report "FULL not asserted"
        severity error;

        ------------------------------------------------------------
        A <= "10"; wait for period;
        A <= "11"; wait for period;
        A <= "01"; wait for period;
        A <= "00"; wait for period;

        wait for period;

        assert PARKFREE = "0000"
        report "Entry in FULL parking affected PARKFREE"
        severity error;

       
        wait for 5*period;

        assert false
        report "End of simulation (edge cases)"
        severity failure;

    end process;

end architecture;