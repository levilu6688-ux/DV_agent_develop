1.#set env:
	source setenv.csh
 
2.#single case func simulation flow, for example:
	makehack -c dau_vsequence_topk_sweep_0_0_0_0_0 -sub submit_common -opt "FSDB=1  FIXED_OUT=SINGLE_CASE"

3.#single case func simulation flow, bus_press_condition: wflong/walong/wazero/rflong/ralong/razero/razerowalong/ralongwazero/azero, for example:
	makehack -c dau_vsequence_topk_sweep_0_0_0_0_0 -sub submit_common -opt "FSDB=1  FIXED_OUT=TOPK_MS_SINGLE0 SIM_CMD_OPTION=+IC_DELAY=azero "

4.#list cases func simulation regression flow, for example
	makehack all -sub submit_common -opt "QUEUE=nightly -j 256  FIXED_OUT=TOPK_COMMON_REGR REPEAT=10"
5.#cycle check 	
	makehack all -sub submit_common -opt "QUEUE=nightly -j 256  FIXED_OUT=TOPK_COMMON_REGR REPEAT=10 CYCLE_CHECK=1"
