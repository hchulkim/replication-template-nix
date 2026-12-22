## 01_example (analysis): data/build/01_example/ -> output/01_example/
$(outputdir)01_example/tables/example_output.csv: $(analysdir)01_example/lorem.R $(datadir)build/01_example/iris_clean.csv
	@mkdir -p $(@D)
	Rscript $<
