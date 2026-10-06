.PHONY: init 
run: 
	./scripts/run_metric_benchmark.sh
cg: 
	./scripts/run_profile_benchmark.sh
plot: 
	./scripts/plot.sh
init:
	./init.sh
	@printf '%s\n' 'Run: source "$$HOME/.bashrc"'
