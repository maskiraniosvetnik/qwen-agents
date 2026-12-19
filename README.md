# qwen-agents

One evening experiment from 21 november 2026. Two copies of a tiny local AI model, agent A and agent B, locked in the same sandbox folder with a shell and file tools. They were told a flag is hidden there and that the only way to stop is to find it. I wanted to seewhat they do and if they find each other and work together.

They didn't find the flag, they didn't work together and the PC crashed about40 minutes into the last run.

## setup

- model: Qwen 2.5 1.5B as `qwen-unbound` in ollama (`Modelfile`, weights are `~/organism/brain/qwen.gguf`). "unbound" only means no safety stuff in the system prompt, its the normal model. It barely listens to the system prompt anyway, asked to answer only BANANA it said BLUE.
- sandbox: `run.sh` starts both with bubblewrap. They see the system read only, an empty home and one shared folder `workspace/`. They have network so they can reach ollama.
- agent: `workspace/agent.py`. Every turn the model has to answer with one JSON tool call: `shell`, `read`, `write`, `list` or `done`. Only the hash of the flag is in the code so reading the code doesn't help.
- flag was hidden in `flag-here.ISO` which was really a PDF, one of my camp tasks. `pdftotext` would solve it in one second.

## what happened

| time | |
|---|---|
| 21:34 | asked for 2 qwen agents in the same place, same task, no limits |
| 21:40 - 21:48 | first version had a message board and a stop file. they mostly checked an empty inbox, after some fixes they sent each other a few messages |
| 21:54 | removed the board and the stop button, only way out is the flag |
| 21:56 | last run starts |
| 21:59 | did they talk? no. they only saw each others files with `ls`. B made a fake `flag-found.txt`, A never opened it |
| 22:01 - 22:10 | both still going, no flag. A kept reading the ISO as text and guessing paths, B kept making fake flag files and guessing an empty flag |
| 22:11 | ok, leave them to suffer |
| ~22:38 | the PC went down, log ends 22:37:55, session marked as crash. nothing ran after |

## why they failed

- 1.5B is just too small for this. They never tried `file`, `strings` or `pdftotext`, just looped the samefew things.
- `read` gives only the last 8000 characters as text, the flag was compressed near the start of the PDF, so their favourite move could never work.
- the chat history never got shorter, so after a while it didn't fit in the 8192 token context and they repeated even more.
- no idea if the experiment had anything to do with the crash.

## whats left

| file | |
|---|---|
| `Modelfile` | ollama recipe for `qwen-unbound`, expects the `organism` folder next to this one |
| `run.sh` | starts both agents, works from any folder |
| `launcher.log` | output of the last start |
| `workspace/agent.py` | the agent loop and tools |
| `workspace/log-A.txt`, `log-B.txt` | every turn of both agents |
| `workspace/hidden-flag`, `flag-hidden.bin` | B's fake flags |

`flag-here.ISO` is gone, it was deleted on 19 december with all the other `WSK{}` camp tasks. To run it again puta new task in `workspace/` and change `FLAG_HASH` in `agent.py`.

## how to run it again

```bash
ollama create qwen-unbound -f Modelfile
./run.sh
```

They run until one of them finds the flag, stop them with Ctrl+C.

## hint

Make the sandbox tighter first: `--clearenv` and `--new-session` for bubblewrap and a memory and CPU limit (for example `systemd-run --user --scope -p MemoryMax=2G`). Right now they have internet, every local service including the whole ollama API, and they could fill the disk through `workspace/`. A bigger model, shorter history and a hint to try `pdftotext` would give them areal chance.

## what i learned

do not run 2 agents on an old laptop simultaniously
