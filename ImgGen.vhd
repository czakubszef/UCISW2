architecture Behavioral of ImgGen is

    -- Constants
    constant MODE_WIDTH  : integer := 640;
    constant MODE_HEIGHT : integer := 480;

    constant SQ_SIZE : integer := MODE_HEIGHT / 10;

    signal Sq_posX : signed (10 downto 0) := (others => '0');
    signal Sq_posY : signed (10 downto 0) := (others => '0');

    signal Sq_dX : signed (4 downto 0);
    signal Sq_dY : signed (4 downto 0);

    signal next_posX, next_posY : signed (10 downto 0);

    signal sPosX, sPosY : signed(10 downto 0);

    --Karwala: drugi kwadrat
    signal Sq2_posX : signed (10 downto 0);
    signal Sq2_posY : signed (10 downto 0);
    signal Sq2_dX : signed (4 downto 0);
    signal Sq2_dY : signed (4 downto 0);
    signal next2_posX, next2_posY : signed (10 downto 0);

begin

    sPosX <= signed( '0' & posX );
    sPosY <= signed( '0' & posY );

    --Karwala: rysowanie dwóch kwadratów
    process( sPosX, sPosY, Sq_posX, Sq_posY, Sq2_posX, Sq2_posY, PosX )
    begin
        if (sPosX >= Sq_posX and sPosX < Sq_posX + SQ_SIZE and
            sPosY >= Sq_posY and sPosY < Sq_posY + SQ_SIZE)
        or
           (sPosX >= Sq2_posX and sPosX < Sq2_posX + SQ_SIZE and
            sPosY >= Sq2_posY and sPosY < Sq2_posY + SQ_SIZE)
        then
            R <= (others => '1');
            G <= (others => '1');
            B <= (others => '1');
        else
            if sPosY < MODE_HEIGHT / 3 then
                R <= PosX( 7 downto 0 );
                G <= (others => '0');
                B <= (others => '0');
            elsif sPosY < MODE_HEIGHT * 2 / 3 then
                R <= (others => '0');
                G <= not PosX( 7 downto 0 );
                B <= (others => '0');
            else
                R <= (others => '0');
                G <= (others => '0');
                B <= PosX( 7 downto 0 );
            end if;
        end if;
    end process;

    next_posX <= Sq_posX + Sq_dX;
    next_posY <= Sq_posY + Sq_dY;

    --Karwala: drugi kwadrat - ruch
    next2_posX <= Sq2_posX + Sq2_dX;
    next2_posY <= Sq2_posY + Sq2_dY;

    process( Clk )
        --Karwala: zmienne pomocnicze do zamiany prędkości
        variable tempX : signed(4 downto 0);
        variable tempY : signed(4 downto 0);
    begin
        if rising_edge( Clk ) then
            if RstN = '0' then

                Sq_posX <= (others => '0');
                Sq_posY <= (others => '0');
                Sq_dX <= to_signed( 5,  5 );
                Sq_dY <= to_signed( 5,  5 );

                --Karwala: inicjalizacja drugiego kwadratu
                Sq2_posX <= to_signed(300,11);   
                Sq2_posY <= to_signed(200,11);   
                Sq2_dX <= to_signed( -5,  5 );
                Sq2_dY <= to_signed( 0,  5 );

            elsif sPosX = MODE_WIDTH - 1  and  sPosY = MODE_HEIGHT - 1 then

                --Karwala: KOLIZJA (zamiana prędkości jak bilard)
                if (Sq_posX < Sq2_posX + SQ_SIZE and
                    Sq_posX + SQ_SIZE > Sq2_posX and
                    Sq_posY < Sq2_posY + SQ_SIZE and
                    Sq_posY + SQ_SIZE > Sq2_posY) then

                    tempX := Sq_dX;
                    tempY := Sq_dY;

                    Sq_dX <= Sq2_dX;
                    Sq_dY <= Sq2_dY;

                    Sq2_dX <= tempX;
                    Sq2_dY <= tempY;

                end if;

                --Karwala: spowalnianie pierwszego kwadratu
                if Sq_dX > 0 then
                    Sq_dX <= Sq_dX -1;
                elsif Sq_dX < 0 then
                    Sq_dX <= Sq_dX +1;
                end if;

                if Sq_dY > 0 then
                    Sq_dY <= Sq_dY -1;
                elsif Sq_dY < 0 then
                    Sq_dY <= Sq_dY +1;
                end if;

                --Karwala: spowalnianie drugiego kwadratu
                if Sq2_dX > 0 then
                    Sq2_dX <= Sq2_dX -1;
                elsif Sq2_dX < 0 then
                    Sq2_dX <= Sq2_dX +1;
                end if;

                if Sq2_dY > 0 then
                    Sq2_dY <= Sq2_dY -1;
                elsif Sq2_dY < 0 then
                    Sq2_dY <= Sq2_dY +1;
                end if;

                --Karwala: ruch pierwszego kwadratu
                if next_posX < 0 then
                    Sq_posX <= ( others => '0' );
                    Sq_dX <= to_signed( 5,  5 );
                elsif next_posX > MODE_WIDTH - SQ_SIZE then
                    Sq_posX <= to_signed( MODE_WIDTH - SQ_SIZE, 11 );
                    Sq_dX <= to_signed( -5,  5 );
                else
                    Sq_posX <= next_posX;
                end if;

                if next_posY < 0 then
                    Sq_posY <= ( others => '0' );
                    Sq_dY <= to_signed( 5,  5 );
                elsif next_posY > MODE_HEIGHT - SQ_SIZE then
                    Sq_posY <= to_signed( MODE_HEIGHT - SQ_SIZE, 11 );
                    Sq_dY <= to_signed( -5,  5 );
                else
                    Sq_posY <= next_posY;
                end if;

                --Karwala: ruch drugiego kwadratu
                if next2_posX < 0 then
                    Sq2_posX <= ( others => '0' );
                    Sq2_dX <= to_signed( 5, 5 );
                elsif next2_posX > MODE_WIDTH - SQ_SIZE then
                    Sq2_posX <= to_signed( MODE_WIDTH - SQ_SIZE, 11 );
                    Sq2_dX <= to_signed( -5, 5 );
                else
                    Sq2_posX <= next2_posX;
                end if;

                if next2_posY < 0 then
                    Sq2_posY <= ( others => '0' );
                    Sq2_dY <= to_signed( 5, 5 );
                elsif next2_posY > MODE_HEIGHT - SQ_SIZE then
                    Sq2_posY <= to_signed( MODE_HEIGHT - SQ_SIZE, 11 );
                    Sq2_dY <= to_signed( -5, 5 );
                else
                    Sq2_posY <= next2_posY;
                end if;

            end if;
        end if;
    end process;

end Behavioral;