# Modules: what each takes in and gives out

Generated from the manifests by `python scripts/catalog.py` (D-78); CI fails when it is stale. An
**encoder** turns a source format (media type) into claims; a **decoder** turns claims into a format;
a **processor** reads claims (terms) and writes claims, beliefs or verifications; an **actuator**
acts on the world from approved claims; an **agent** module is a skill a harness agent follows.
Terms are CURIEs of the vocabulary packs (`ontology/packs.yaml`); ops are change-set operations.

## Encoders

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **encoder-backstage** 0.2.0<br>Backstage encoder | encoder | `application/yaml` (Backstage catalog descriptors, catalog-info.yaml) | `add_artifact`<br>`add_claim`<br>`set_status`<br>`backstage:Component` (and Resource, System, Domain, API, Group, User: rdf:type)<br>`backstage:ownedBy`<br>`backstage:partOf`<br>`backstage:providesApi`<br>`backstage:consumesApi`<br>`backstage:dependsOn`<br>`backstage:memberOf`<br>`backstage:childOf`<br>`morphogen:fills`<br>`backstage:type`<br>`backstage:lifecycle`<br>`backstage:tag`<br>`backstage:annotation` (backstage:annotationKey as qualifier)<br>`rdfs:label`<br>`dcterms:description` | manual |
| **encoder-bpmn** 0.1.0<br>BPMN encoder | encoder | `application/bpmn+xml` (BPMN 2.0) | `add_artifact`<br>`add_claim`<br>`set_status`<br>`bbo:Process`<br>`bbo:Task` (and the other flow-node classes)<br>`bbo:has_nextFlowNode`<br>`bbo:has_container`<br>`bbo:Role`<br>`bbo:has_resource`<br>`rdfs:label` | manual |
| **encoder-compose** 0.1.0<br>Compose encoder | encoder | `application/yaml` (compose files, the Compose Specification) | `add_artifact`<br>`add_claim`<br>`set_status`<br>`kkt:ServiceTemplate` (rdf:type)<br>`kkt:NodeTemplate` (rdf:type)<br>`kkt:hasArtifact`<br>`kkt:memberOf`<br>`kkt:nodeType`<br>`kkt:dependsOn`<br>`kkt:propertyValue` (kkt:propertyName as qualifier: image, profile, port, volume, environment)<br>`rdfs:label` | manual |
| **encoder-eventlog** 0.1.0<br>Event-log encoder | encoder, observation-aggregator | `text/csv` (case, activity, timestamp, resource columns)<br>`application/xml` (XES event log) | `add_artifact`<br>`add_claim`<br>`set_status`<br>`bbo:has_nextFlowNode` (observed)<br>`bbo:has_container`<br>`sosa:hasSimpleResult` (counts and waits per window, sosa:observedProperty urn:kk:property:*)<br>`rdfs:label` | manual |
| **encoder-interaction** 0.2.0<br>Interaction encoder | encoder | `application/jsonl` (chat: one message or action per line)<br>`application/jsonl` (a Claude Code session transcript) | `add_artifact`<br>`add_claim`<br>`set_status`<br>`text/plain` (the rendered transcript, the artifact every claim quotes)<br>`as:Note`<br>`as:content`<br>`as:attributedTo`<br>`as:context`<br>`as:inReplyTo`<br>`as:published`<br>`prov:Activity`<br>`as:actor`<br>`as:instrument`<br>`prov:used`<br>`as:Person`<br>`as:Application`<br>`as:Service`<br>`as:OrderedCollection`<br>`dcterms:type`<br>`dcterms:isPartOf` | manual |
| **encoder-morphogen** 0.1.0<br>Morphogen encoder | encoder | `application/vnd.sqlite3` (Morphogen's evidence log, <git common dir>/morphogen/evidence.db) | `add_artifact`<br>`add_claim`<br>`dqv:value` (dqv:isMeasurementOf, dqv:computedOn as qualifiers)<br>`prov:used` | manual |
| **encoder-papers** 0.1.0<br>Paper encoder | encoder | `application/jsonl` (one paper per line: SciFact or BEIR) | `add_artifact`<br>`add_claim`<br>`fabio:ResearchPaper`<br>`dcterms:title`<br>`dcterms:abstract` | manual |
| **encoder-substrate** 0.2.0<br>Substrate store encoder | encoder | `application/x-substrate-store` (Substrate's store: Postgres schema store, read with --store) | `add_claim`<br>`set_status`<br>`wdt:P31` (instance of)<br>`wdt:P279` (subclass of)<br>`wdt:P527` (has part)<br>`wdt:P3831` (object has role)<br>`wdt:P973` (described at URL)<br>`wdt:P585` (point in time)<br>`wdt:P2302` (property constraint)<br>`wdt:P1793` (format as regex)<br>`wdt:P2308` (class)<br>`wdt:P2305` (item of property constraint)<br>`wdt:P2241` (reason for deprecated rank)<br>`substrate:requiresInterface`<br>`substrate:providesInterface`<br>`substrate:forRole`<br>`substrate:catalogId`<br>`substrate:inCatalog`<br>`substrate:hasGoal`<br>`substrate:metric`<br>`substrate:target`<br>`substrate:measurement`<br>`substrate:forGoal`<br>`substrate:verdict`<br>`substrate:against`<br>`backstage:consumesApi` (Substrate's v1 relation)<br>`backstage:providesApi` (Substrate's v1 relation)<br>`backstage:dependsOn` (Substrate's v1 relation)<br>`backstage:partOf` (Substrate's v1 relation)<br>`rdfs:label`<br>`dcterms:description`<br>`skos:altLabel` | manual |
| **observer-prometheus** 0.1.0<br>Metrics observer: Prometheus | observation-aggregator, source-connector | `application/json` (Prometheus HTTP API query results) | `add_claim`<br>`sosa:hasSimpleResult` (per window, sosa:observedProperty urn:kk:property:*)<br>`kkt:connectsTo` (calls, per window, from queries with an edge: an OpenTelemetry service graph; D-100) | schedule: every KK_WINDOW_SECONDS |
| **self-encoder** 0.3.0<br>Repository encoder (self-model first) | source-connector, encoder | `inode/directory` (a repository checkout, git or not)<br>`text/markdown` (documents and their headings)<br>`application/toml` (pyproject.toml, Cargo.toml)<br>`application/json` (package.json)<br>`text/plain` (requirements.txt, go.mod) | `add_artifact`<br>`add_claim`<br>`schema:SoftwareSourceCode`<br>`schema:softwareRequirements`<br>`schema:version`<br>`dcterms:hasPart`<br>`dcterms:title` | manual<br>schedule: on git change (e.g. a git hook or the harness) |

## Processors

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **anomaly** 0.1.0<br>Anomaly processor | reasoner | `sosa:Observation` (sosa:hasSimpleResult per window)<br>`bbo:maxValue` (documented limits) | `add_claim`<br>`oa:Annotation` (dcterms:type urn:kk:anomaly-kind:*, oa:hasTarget the node, oa:bodyValue) | pattern: ? sosa:hasSimpleResult ?<br>pattern: ? bbo:maxValue ?<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **belief-corroboration** 0.4.0<br>Belief model: corroboration counting v0 | belief-model | `claim`<br>`verification`<br>`cito:supports`<br>`cito:refutes` | `add_belief` | notify: kernel_change_set<br>schedule: every 30s (sweep; NOTIFY is not durable) |
| **conformance** 0.2.0<br>Conformance processor | reasoner | `bbo:has_nextFlowNode` (documented and observed)<br>`sosa:Observation` (directly-follows counts, waits, case counts)<br>`bbo:maxValue` (documented limits) | `add_claim`<br>`set_status`<br>`oa:Annotation` (a discrepancy: dcterms:type urn:kk:discrepancy-kind:*, oa:hasTarget the steps, oa:bodyValue) | pattern: ? bbo:has_nextFlowNode ?<br>pattern: ? sosa:hasSimpleResult ?<br>pattern: ? bbo:maxValue ?<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **constraints-wikidata** 0.1.0<br>Wikidata property constraints | verifier | `claim` (on a property constrained by a wdt:P2302 claim; reads the substrate.usable view) | `add_verification` | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |
| **detectors** 0.1.0<br>Detectors | detector | `claim` (whatever a registered detector's query reads in api.claims and api.edges) | `prov:Activity` (an event: dcterms:type urn:kk:event-kind:formed or :dissolved, as:instrument the detector, prov:used the match, dcterms:relation each node, as:published the time)<br>`prov:Entity` (a match: dcterms:type the detector, rdfs:label its key) | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |
| **ingest-filter-gitleaks** 0.2.0<br>Ingest filter: secrets (gitleaks) | ingest-filter | `*/*` (files about to be stored) | `artifact` (only what passes; findings are reported, never stored) | manual |
| **learner-process** 0.1.0<br>Process learner | consolidator | `oa:Annotation` (a confirmed discrepancy)<br>`sosa:Observation` (case counts) | `add_claim`<br>`bbo:has_nextFlowNode` (learned, inferred)<br>`oa:Annotation` (dcterms:type urn:kk:revision-kind:add-path) | pattern: ? dcterms:type urn:kk:discrepancy-kind:*<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **map-drift** 0.1.0<br>Map drift processor | reasoner | `kkt:dependsOn` (declared, and every predicate mapped to it, e.g. backstage:dependsOn)<br>`kkt:hasRequirement` (declared, and every predicate mapped to it, e.g. backstage:consumesApi)<br>`kkt:hasCapability` (declared, and every predicate mapped to it, e.g. backstage:providesApi)<br>`kkt:connectsTo` (calls: observed by the metrics observer)<br>`skos:closeMatch` (the mappings pack) | `add_claim`<br>`set_status`<br>`oa:Annotation` (a gap: dcterms:type urn:kk:discrepancy-kind:undeclared-call or unobserved-call, oa:hasTarget both parts, oa:bodyValue) | pattern: ? kkt:connectsTo ?<br>pattern: ? kkt:dependsOn ?<br>pattern: ? backstage:* ?<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **map-gaps** 0.1.0<br>Map gap processor | reasoner | `bbo:has_container` (steps extracted from what people said)<br>`bbo:has_nextFlowNode`<br>`bbo:has_resource` (the post that does a step)<br>`org:Post`<br>`org:holds`<br>`org:heldBy`<br>`org:reportsTo`<br>`org:postIn`<br>`org:hasPost` | `add_claim`<br>`set_status`<br>`oa:Annotation` (a gap: dcterms:type urn:kk:gap-kind:*, oa:hasTarget the step or post, oa:bodyValue the question) | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **memory-extractor** 0.1.0<br>Memory extractor | consolidator | `as:Note` | `add_claim`<br>`set_status` | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |
| **process-kpis** 0.1.0<br>Process KPIs | observation-aggregator | `sosa:hasSimpleResult` (case-count of a process, citing the event-log artifact)<br>`bbo:maxValue` (a person's target for a KPI)<br>`bbo:minValue` (a person's target for a KPI) | `add_claim`<br>`set_status`<br>`sosa:hasSimpleResult` (KPIs per window: cases-in-window, cycle-time-median-seconds, cycle-time-p90-seconds, rework-rate, throughput-per-day, cost-per-case, handoffs-per-case; qualifier urn:kk:property:target-status met or missed) | pattern: ? sosa:hasSimpleResult ?<br>pattern: ? bbo:maxValue ?<br>pattern: ? bbo:minValue ?<br>schedule: every KK_SWEEP_SECONDS (sweep; NOTIFY is not durable) |
| **recall-dense** 0.1.0<br>Recall: dense embeddings fused with BM25 | recall-index | `claim`<br>`redaction` | `application/json` (api.recall_hybrid: ranked claim ids) | notify: kernel_change_set<br>notify: kernel_redaction<br>schedule: every KK_SWEEP_SECONDS |
| **recall-index** 0.1.0<br>Recall index: BM25 | recall-index | `claim`<br>`redaction` | `application/json` (api.recall: ranked claim ids) | notify: kernel_change_set<br>notify: kernel_redaction<br>schedule: every KK_SWEEP_SECONDS |
| **truth-maintenance** 0.1.0<br>Truth maintenance | verifier | `claim` (with derived_from)<br>`set_status` | `add_verification` | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |
| **validator-shacl** 0.3.1<br>Change-set validator (JSON Schema + SHACL) | shape-validator | `change_set` | `change_set` (its validation report and status) | notify: kernel_change_set<br>schedule: every 30s (sweep; NOTIFY is not durable) |
| **verifier-quotes** 0.2.0<br>Quote verifier | verifier | `claim` (extracted, with a quote)<br>`artifact` | `add_verification` | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |
| **watcher-spans** 0.1.0<br>Span watcher | verifier | `claim` (with a quoted reference whose span is a line range of a file: source) | `add_verification` | notify: kernel_change_set<br>schedule: every KK_SWEEP_SECONDS |

## Decoders

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **decoder-compose** 0.1.0<br>Compose decoder | decoder | `kkt:ServiceTemplate`<br>`kkt:NodeTemplate` | `application/yaml` (a compose file) | manual |
| **view-substrate** 0.3.0<br>Substrate read model | read-model | `wdt:P527` (has part) with the qualifier wdt:P3831 (object of statement has role)<br>`substrate:requiresInterface`<br>`substrate:providesInterface`<br>`rdfs:label` (items in Substrate's namespaces)<br>`dcterms:description`<br>`skos:altLabel` | `application/sql` (views and functions in schema substrate: usable, flag, violations, entity, entity_text, wholes, label, search, page, map, map_nodes, alternatives) | — |

## Actuators

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **actuator-compose** 0.1.0<br>Actuator: compose services | actuator, orchestrator-driver | `sosa:Actuation` (an approved plan step: dcterms:type scale or restart, sosa:hasFeatureOfInterest the service) | `run` (what it did, before and after; it never writes claims) | notify: kernel_change_set (applied) |

## Agents

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **skill-adaptation-planning** 0.1.0<br>Skill: plan an adaptation | agent-skill | `oa:Annotation` (an anomaly) | `add_claim`<br>`pplan:Plan`<br>`sosa:Actuation` (plan steps, review lane) | manual |
| **skill-interview** 0.1.0<br>Skill: interview a person to map the organisation and its processes | agent-skill | `as:Note` (the person's messages, recorded by the interaction encoder)<br>`oa:Annotation` (the gaps: dcterms:type urn:kk:gap-kind:*) | `add_claim`<br>`org:Post`<br>`org:OrganizationalUnit`<br>`org:FormalOrganization`<br>`prov:Person`<br>`org:holds` (extracted, with the quote)<br>`org:reportsTo`<br>`org:postIn`<br>`org:unitOf`<br>`bbo:has_nextFlowNode` (extracted, with the quote)<br>`bbo:has_resource` (the post that does a step) | manual |
| **skill-process-extraction** 0.1.0<br>Skill: extract processes from text | agent-skill | `text/markdown` (a written procedure)<br>`text/plain` | `add_artifact`<br>`add_claim`<br>`bbo:has_nextFlowNode` (extracted, with the quote)<br>`bbo:maxValue` (time limits, with the quote) | manual |

## Controls

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **evaluator** 0.1.0<br>Evaluator | evaluator | `application/json` (an eval run file) | `add_artifact`<br>`add_claim`<br>`dqv:value` (dqv:isMeasurementOf, dqv:computedOn as qualifiers) | manual |

## Interfaces

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **kernel-mcp** 0.11.0<br>Kernel MCP server | agent-interface | `claim`<br>`change_set`<br>`run` | `add_claim` (and every op, as the calling agent)<br>`as:Note`<br>`as:content`<br>`dcterms:type`<br>`dcterms:subject`<br>`application/json` (MCP tool results) | — |
| **ui** 0.3.1<br>Web UI shell | ui | `claim`<br>`change_set` | `text/html` (the shell at /ui) | — |
| **view-bpm** 0.3.1<br>Processes | ui | `bbo:has_nextFlowNode`<br>`sosa:Observation`<br>`oa:Annotation`<br>`sosa:hasSimpleResult` (process KPIs: value, window, target-status qualifier) | `text/html` (the Processes view)<br>`application/bpmn+xml` (the documented process, learned paths included) | — |
| **view-devops** 0.1.0<br>Devops | ui | `sosa:Observation`<br>`oa:Annotation`<br>`sosa:Actuation`<br>`run` | `text/html` (the Devops view) | — |
| **view-map** 0.1.0<br>Map | ui | `org:reportsTo`<br>`org:holds`<br>`bbo:has_nextFlowNode`<br>`oa:Annotation` | `text/html` (the Map view)<br>`add_claim` (a person's edits, as change sets attributed to them) | — |
| **view-modules** 0.1.0<br>Modules | ui | `kk:Module` | `text/html` (the Modules view) | — |

## Packs

| Module | Slots | Takes in | Gives out | Runs on |
| --- | --- | --- | --- | --- |
| **pack-loader** 0.1.0<br>Vocabulary pack loader | vocabulary-pack | `text/turtle` (vocabulary pack files) | `add_claim`<br>`rdfs:Class`<br>`rdf:Property`<br>`skos:Concept` | — |

## Distributions

Preset bundles of the modules above (`distributions/<name>/distribution.yaml`, D-118); `kk up --distribution <name>` starts one as its own stack.

| Distribution | Does | Modules | Views | Demo |
| --- | --- | --- | --- | --- |
| **business** | Org and process maps built from conversations, interactively first, with event logs mined beside them and drift against the declared map flagged. | skill-interview, encoder-interaction, map-gaps, view-map, encoder-eventlog, encoder-bpmn, skill-process-extraction, conformance, process-kpis, view-bpm, learner-process, map-drift | view-map, view-bpm | interview |
| **devops** | The MAPE-K loop on a running service: observations, anomalies, a proposed adaptation a person approves, and an actuator that carries it out. | observer-prometheus, anomaly, skill-adaptation-planning, actuator-compose, view-devops | view-devops | devops |
| **papers** | Papers read into cited claims, recalled by search, with their quotes checked against the source and answers scored as claims. | encoder-papers, recall-index, verifier-quotes, evaluator, view-modules | view-modules | none |
| **process-maps** | Documented against actual: an event log and a BPMN model compared, deviations ranked with their cases, and a model that learns from what people approve. | encoder-eventlog, encoder-bpmn, skill-process-extraction, conformance, process-kpis, view-bpm, learner-process | view-bpm | order-to-cash |

