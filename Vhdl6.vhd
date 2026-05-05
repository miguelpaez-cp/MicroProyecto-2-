library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Top-level de prueba para RAM síncrona en Cyclone III (DE0)
-- SW[9..6] -> addr
-- SW[7..0] -> data_in
-- KEY0 (activo en bajo) -> wr_en
-- LEDR[7..0] <- data_out

entity ram_top is
  port (
    CLOCK_50 : in  std_logic;
    KEY      : in  std_logic_vector(0 downto 0);
    SW       : in  std_logic_vector(9 downto 0);
    LEDR     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of ram_top is
  signal wr_en_s   : std_logic;
  signal addr_s    : std_logic_vector(3 downto 0);
  signal din_s     : std_logic_vector(7 downto 0);
  signal dout_s    : std_logic_vector(7 downto 0);
begin
  addr_s  <= SW(9 downto 6);
  din_s   <= SW(7 downto 0);
  wr_en_s <= not KEY(0);  -- activo en bajo

  u_ram : entity work.ram_sincrona
    generic map (
      DATA_WIDTH => 8,
      ADDR_WIDTH => 4,
      RDW_MODE   => "READ_FIRST"
    )
    port map (
      clk      => CLOCK_50,
      rd_en    => '1',
      wr_en    => wr_en_s,
      addr     => addr_s,
      data_in  => din_s,
      data_out => dout_s
    );

  LEDR <= dout_s;
end architecture;