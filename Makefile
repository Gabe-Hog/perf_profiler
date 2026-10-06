.PHONY: init 
run: 
	./scripts/run_benchmark.sh
cg: 
	./scripts/run_cg_benchmark.sh
plot: 
	./scripts/plot.sh
init:
	./init.sh
	@printf '%s\n' 'Run: source "$$HOME/.bashrc"'
