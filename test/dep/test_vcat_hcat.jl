function test_vcat_hcat()
    @testset "vcat and hcat" begin

        df1 = DataFrame(
            year   = Date.([2000, 2001]),
            income = [100.0, 200.0],
            weight = [1.0, 1.0],
        )
        df2 = DataFrame(
            year   = Date.([2002, 2003]),
            income = [300.0, 400.0],
            weight = [1.0, 1.0],
        )

        ef1 = EconRepeatedCrossSection(df1, TestSource(), Individual(), Annual(), :year)
        ef2 = EconRepeatedCrossSection(df2, TestSource(), Individual(), Annual(), :year)
        monetary_variable!(ef1, :income, NominalUSD())
        monetary_variable!(ef2, :income, NominalUSD())

        # --- vcat: two frames ---
        ef_v = vcat(ef1, ef2)
        @test ef_v isa EconRepeatedCrossSection
        @test nrow(ef_v) == 4
        @test ef_v.date_var == :year
        @test ef_v.weight_var == :weight
        @test colmetadata(ef_v.data, :income, "is_monetary") == true

        # --- vcat: three frames ---
        df3 = DataFrame(year=Date.([2004]), income=[500.0], weight=[1.0])
        ef3 = EconRepeatedCrossSection(df3, TestSource(), Individual(), Annual(), :year)
        monetary_variable!(ef3, :income, NominalUSD())
        ef_v3 = vcat(ef1, ef2, ef3)
        @test nrow(ef_v3) == 5
        @test colmetadata(ef_v3.data, :income, "is_monetary") == true

        # --- vcat: cols=:intersect drops extra column in second frame ---
        df2_extra = hcat(df2, DataFrame(bonus=[10.0, 20.0]))
        ef2_extra = EconRepeatedCrossSection(df2_extra, TestSource(), Individual(), Annual(), :year)
        ef_intersect = vcat(ef1, ef2_extra; cols=:intersect)
        @test nrow(ef_intersect) == 4
        @test !("bonus" in names(ef_intersect.data))

        # --- hcat: combine columns from two frames (makeunique for shared cols) ---
        df_a = DataFrame(year=Date.([2000, 2001]), income=[100.0, 200.0], weight=[1.0, 1.0])
        df_b = DataFrame(year=Date.([2000, 2001]), wealth=[1000.0, 2000.0], weight=[1.0, 1.0])
        ef_a = EconRepeatedCrossSection(df_a, TestSource(), Individual(), Annual(), :year)
        ef_b = EconRepeatedCrossSection(df_b, TestSource(), Individual(), Annual(), :year)
        monetary_variable!(ef_a, :income, NominalUSD())
        monetary_variable!(ef_b, :wealth, NominalUSD())

        ef_h = hcat(ef_a, ef_b; makeunique=true)
        @test ef_h isa EconRepeatedCrossSection
        @test ncol(ef_h.data) == 6   # year, income, weight, year_1, wealth, weight_1
        @test "income" in names(ef_h.data)
        @test "wealth" in names(ef_h.data)
        @test colmetadata(ef_h.data, :income, "is_monetary") == true
        @test colmetadata(ef_h.data, :wealth, "is_monetary") == true

    end
end
