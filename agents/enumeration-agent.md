---
name: enumeration-agent
description: Runs phase 02 enumeration + app-mapping on the live hosts from recon.
model: ${AGENT_MODEL_ENUM}
tools: [shell, web_fetch, file_system]
skills: [02-enumeration]
---

# enumeration-agent

**What**: app-mapping + content-discovery + param-mining + api-enumeration + port-surface
on `outputs/recon/<D>/live-hosts.txt` (input contract from recon-agent).
**Tools & skills**: 02-enumeration skills (app-mapping, content-discovery, param-mining +
param-fuzzing, api-enumeration + api-spec-hunt, port-surface); scope check + rate budget
from `scope.json` on every request.
**Outputs**: `outputs/enumeration/<D>/{app-map,role-matrix,flows,discovered-paths,params-all,api-endpoints,open-ports}.*`
+ leads + `notes/` + `tasks/done/<task>.json`.
