#!/bin/bash

session="molsieve"

export LD_LIBRARY_PATH=$PWD/lammps/install/lib:$LD_LIBRARY_PATH

tmux new-session -d -s $session

# launch uvicorn server
tmux send-keys -t $session:0 'uv run uvicorn molsieve.main:app --host 0.0.0.0' C-m

# launch celery
tmux new-window -t $session:1
tmux send-keys -t $session:1 'uv run celery -A molsieve.background_worker.celery worker -l INFO' C-m

tmux attach-session -t $session
