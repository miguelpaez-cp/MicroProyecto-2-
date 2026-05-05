library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Top-level de prueba para ROM síncrona en Cyclone III (DE0)
-- SW[3..0] -> addr
-- LEDR[7..0] <- data_out

entity rom_top is
  port (
    CLOCK_50 : in  std_logic;
    SW       : in  std_logic_vector(3 downto 0);
    LEDR     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of rom_top is
  signal addr_s : std_logic_vector(3 downto 0);
  signal q_s    : std_logic_vector(7 downto 0);
begin
  addr_s <= SW;

  u_rom: entity work.rom_sync
    generic map (DATA_WIDTH=>8, ADDR_WIDTH=>4)
    port map (
      clk      => CLOCK_50,
      addr     => addr_s,
      data_out => q_s
    );

  LEDR <= q_s;
end architecture;
