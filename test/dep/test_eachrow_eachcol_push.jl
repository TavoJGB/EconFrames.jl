function test_eachrow_eachcol_push()
    df = DataFrame(
        year   = Date.([2000, 2001, 2002]),
        income = [100.0, 200.0, 300.0],
        weight = [1.0, 1.0, 1.0],
    )
    ef = EconRepeatedCrossSection(df, TestSource(), Individual(), Annual(), :year)
    monetary_variable!(ef, :income, NominalUSD())

    @testset "eachrow" begin
        rows = collect(eachrow(ef))
        @test length(rows) == 3
        @test rows[1][:income] == 100.0
        @test rows[2][:year] == Date(2001)
        # Confirm it's a DataFrameRow (backed by the underlying data)
        @test rows[1] isa DataFrameRow
    end

    @testset "eachcol" begin
        cols = collect(eachcol(ef))
        @test length(cols) == 3   # year, income, weight
        # Column values match the original data
        income_col = cols[findfirst(==("income"), names(ef))]
        @test income_col == [100.0, 200.0, 300.0]
    end

    @testset "push! with NamedTuple" begin
        ef2 = deepcopy(ef)
        push!(ef2, (year=Date(2003), income=400.0, weight=1.0))
        @test nrow(ef2) == 4
        @test ef2.data[4, :income] == 400.0
        @test ef2.data[4, :year] == Date(2003)
        # Monetary metadata must survive the push
        @test colmetadata(ef2.data, :income, "is_monetary") == true
    end

    @testset "push! with Dict" begin
        ef3 = deepcopy(ef)
        push!(ef3, Dict(:year => Date(2003), :income => 400.0, :weight => 1.0))
        @test nrow(ef3) == 4
        @test colmetadata(ef3.data, :income, "is_monetary") == true
    end

    @testset "push! returns the EconFrame" begin
        ef4 = deepcopy(ef)
        result = push!(ef4, (year=Date(2003), income=400.0, weight=1.0))
        @test result === ef4
    end
end
