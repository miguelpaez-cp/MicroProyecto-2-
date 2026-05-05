library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Importación de componentes definidos en el Package
library work;
use work.pkg_proyecto.all;

entity fms is
    port (
        CLOCK_50  : in  std_logic;                     -- Reloj maestro de la FPGA
        KEY       : in  std_logic_vector(1 downto 0);  -- KEY0: Reset, KEY1: Start
        SW        : in  std_logic_vector(3 downto 0);  -- Direcciones para lectura manual
        HEX0      : out std_logic_vector(6 downto 0);  -- Display para dato RAM (Bajo)
        HEX1      : out std_logic_vector(6 downto 0);  -- Display para dato RAM (Alto)
        HEX2      : out std_logic_vector(6 downto 0)   -- Display para dirección actual
    );
end entity;

architecture rtl of fms is
    -- Definición de estados de la Unidad de Control
    type state_type is (ST_IDLE, ST_COPY, ST_DONE);
    signal estado_actual : state_type := ST_IDLE;

    -- Señales internas de control y buses de datos
    signal tick_s, we_s, rst_s : std_logic;
    signal addr_fsm : unsigned(3 downto 0) := (others => '0');
    signal addr_mux : std_logic_vector(3 downto 0);
    signal bus_datos, ram_out_s : std_logic_vector(7 downto 0);

begin
    -- Inversión de lógica para el Reset (KEY0 es activo en bajo)
    rst_s <= not KEY(0);

    -----------------------------------------------------
    -- BLOQUE 1: INSTANCIACIÓN DE COMPONENTES DEL SISTEMA
    -----------------------------------------------------
    
    -- Divisor de frecuencia para temporizar la copia
    u_divisor : divisor_frecuencia port map (reloj_entrada => CLOCK_50, tick_1s => tick_s);
    
    -- Memoria ROM (Fuente de datos)
    u_rom     : rom_sync port map (clk => CLOCK_50, addr => addr_mux, data_out => bus_datos);
    
    -- Memoria RAM (Destino de datos)
    u_ram     : ram_sincrona port map (clk => CLOCK_50, rd_en => '1', wr_en => we_s, addr => addr_mux, data_in => bus_datos, data_out => ram_out_s);

    -----------------------------------------------------
    -- BLOQUE 2: DECODIFICADORES DE 7 SEGMENTOS
    -----------------------------------------------------
    
    u_hex0 : seg7 port map ( bin => ram_out_s(3 downto 0), seg => HEX0 ); -- Nibble inferior del dato
    u_hex1 : seg7 port map ( bin => ram_out_s(7 downto 4), seg => HEX1 ); -- Nibble superior del dato
    u_hex2 : seg7 port map ( bin => addr_mux,             seg => HEX2 ); -- Dirección en curso

    -----------------------------------------------------
    -- BLOQUE 3: CAMINO DE DATOS Y UNIDAD DE CONTROL
    -----------------------------------------------------

    -- Multiplexor de direcciones: Conmuta entre control automático (FSM) y manual (Switches)
    addr_mux <= std_logic_vector(addr_fsm) when estado_actual = ST_COPY else SW;

    -- Máquina de Estados Finitos (FSM)
    process(CLOCK_50, rst_s)
    begin
        if rst_s = '1' then
            estado_actual <= ST_IDLE;
            addr_fsm <= (others => '0');
            we_s <= '0';
        elsif rising_edge(CLOCK_50) then
            case estado_actual is
                
                -- Reposo: Espera pulsación de KEY1 para iniciar
                when ST_IDLE =>
                    we_s <= '0'; addr_fsm <= (others => '0');
                    if KEY(1) = '0' then estado_actual <= ST_COPY; end if;

                -- Copia: Transfiere secuencialmente de ROM a RAM usando el tick
                when ST_COPY =>
                    if tick_s = '1' then
                        we_s <= '1'; -- Habilita escritura en RAM
                        if addr_fsm = 15 then 
                            estado_actual <= ST_DONE; -- Fin de memoria
                        else 
                            addr_fsm <= addr_fsm + 1; -- Incremento de dirección
                        end if;
                    else 
                        we_s <= '0'; -- Espera síncrona
                    end if;

                -- Finalizado: Deshabilita escritura y permite inspección manual
                when ST_DONE => 
                    we_s <= '0';

            end case;
        end if;
    end process;
    
end architecture;