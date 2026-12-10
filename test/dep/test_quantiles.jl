function test_assign_quantiles_range_labels()
    @testset "Assign Quantiles Range Labels" begin
        df = DataFrame(
            year = Date.([2000 for _ in 1:10]),
            wealth_a = collect(1.0:10.0),
            weight = ones(10)
        )

        ef = EconRepeatedCrossSection(df, TestSource(), Household(), Annual(), :year;
                                      weight_var=:weight)

        quants = [0.20, 0.40, 0.60, 0.80]
        assign_quantiles!(ef, :wealth_a, quants; by=[:year], col_name="liqwth")

        expected = Set(["0-20", "20-40", "40-60", "60-80", "80-100"])
        actual = Set(ef.data[!, :liqwth_quant])

        @test actual == expected
    end
end

function test_assign_groups_dataframe()
    @testset "Assign Groups DataFrame" begin
        df = DataFrame(age = [20, 25, 34, 35, 70])

        assign_groups!(df, :age, [25, 35, 65])

        @test df[!, :age_bin] == [1, 2, 2, 3, 4]
        @test df[!, :age_group] == ["<25", "25-34", "25-34", "35-64", "≥65"]
    end
end

function test_assign_groups_econframe_keeps_metadata()
    @testset "Assign Groups EconFrame Metadata" begin
        df = DataFrame(
            year = Date.([2000 for _ in 1:5]),
            age = [20, 25, 34, 35, 70]
        )
        DataFrames.colmetadata!(df, :age, "unit", "years"; style=:default)

        ef = EconRepeatedCrossSection(df, TestSource(), Household(), Annual(), :year)
        assign_groups!(ef, :age, [25, 35, 65])

        @test DataFrames.colmetadata(ef.data, :age, "unit") == "years"
        @test !("unit" in DataFrames.colmetadatakeys(ef.data, :age_bin))
        @test !("unit" in DataFrames.colmetadatakeys(ef.data, :age_group))
    end
end
