# Master pipeline: includes every task's .mk file (paths relative to repo root).
# Directory variables (builddir, analysdir, datadir, outputdir) come from the root Makefile.

include $(builddir)01_example/task.mk
include $(analysdir)01_example/task.mk
