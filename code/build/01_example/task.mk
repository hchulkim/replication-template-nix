## 01_example (build): raw data -> data/build/01_example/
$(datadir)build/01_example/iris_clean.csv: $(builddir)01_example/lorem.R $(builddir)01_example/00-functions.R
	@mkdir -p $(@D)
	Rscript $<
