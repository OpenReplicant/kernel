-- T3 gate: run after modules/pack-loader/packs.sql. Raises on the first failure.
do $$
declare
  missing text;
  n int;
begin
  -- Every property the self-encoder (T6) writes is approved.
  select string_agg(p, ', ') into missing
  from unnest(array[
    'kk:fills', 'kk:moduleKind', 'owl:versionInfo', 'kk:runsAs', 'kk:protected',
    'kk:slotContract', 'kk:cardinality',
    'kkt:nodeType', 'kkt:propertyValue', 'kkt:propertyName', 'kkt:memberOf',
    'kkt:dependsOn', 'kkt:hostedOn', 'kkt:connectsTo', 'kkt:hasAffordance', 'kkt:hasRequirement',
    'kkt:substitutes', 'kkt:substitutedBy',
    'dcterms:license', 'rdfs:label']) p
  where not kernel.is_approved_property(kernel.expand(p));
  if missing is not null then
    raise exception 'T3: properties not approved: %', missing;
  end if;
  raise notice 'ok: every self-encoder property is approved';

  -- Every kk/kkt/kkp/backstage/substrate/morphogen property typed in a pack is approved.
  select count(*) into n from kernel.claim c
  where c.predicate = kernel.expand('rdf:type')
    and c.object_entity in (kernel.expand('rdf:Property'), kernel.expand('owl:ObjectProperty'),
                            kernel.expand('owl:DatatypeProperty'), kernel.expand('owl:AnnotationProperty'))
    and c.subject like 'https://w3id.org/knowledge-kernel/%';
  if n <> 66 then
    raise exception 'T3: expected 66 kk/kkt/kkp/backstage/substrate/morphogen properties typed, found %', n;
  end if;
  raise notice 'ok: 66 kk/kkt/kkp/backstage/substrate/morphogen properties typed';

  -- Milestone 2 vocabularies (D-47): the BBO and SOSA terms the process and devops modules write.
  select string_agg(p, ', ') into missing
  from unnest(array[
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#has_nextFlowNode',
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#has_previousFlowNode',
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#has_flowElements',
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#has_container',
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#has_resource',
    'http://www.w3.org/ns/sosa/hasSimpleResult', 'http://www.w3.org/ns/sosa/observedProperty',
    'http://www.w3.org/ns/sosa/hasFeatureOfInterest', 'http://www.w3.org/ns/sosa/madeBySensor',
    'http://www.w3.org/ns/sosa/madeByActuator', 'http://www.w3.org/ns/sosa/actsOnProperty',
    'rdfs:isDefinedBy', 'dcterms:type', 'oa:hasTarget', 'oa:bodyValue',
    'https://www.irit.fr/recherches/MELODI/ontologies/BBO#maxValue']) p
  where not kernel.is_approved_property(kernel.expand(p));
  if missing is not null then
    raise exception 'M2-T0: properties not approved: %', missing;
  end if;
  raise notice 'ok: BBO, SOSA and Web Annotation properties approved';

  select count(*) into n from kernel.claim
  where predicate = kernel.expand('skos:closeMatch')
    and subject = 'https://www.irit.fr/recherches/MELODI/ontologies/BBO#Process'
    and object_entity = kernel.expand('pplan:Plan');
  if n <> 1 then
    raise exception 'M2-T0: bbo:Process is not mapped to pplan:Plan';
  end if;
  raise notice 'ok: pack mappings installed';

  -- D-100: Backstage's catalog in its own terms, mapped to kk-tosca and ORG.
  select string_agg(p, ', ') into missing
  from unnest(array['ownedBy', 'partOf', 'providesApi', 'consumesApi', 'dependsOn', 'memberOf', 'childOf',
                    'type', 'lifecycle', 'tag', 'annotation', 'annotationKey']) p
  where not kernel.is_approved_property('https://w3id.org/knowledge-kernel/backstage#' || p);
  if missing is not null then
    raise exception 'D-100: Backstage properties not approved: %', missing;
  end if;
  select count(*) into n from kernel.claim
  where predicate = kernel.expand('skos:closeMatch')
    and subject = 'https://w3id.org/knowledge-kernel/backstage#dependsOn'
    and object_entity = kernel.expand('kkt:dependsOn');
  if n <> 1 then
    raise exception 'D-100: backstage:dependsOn is not mapped to kkt:dependsOn';
  end if;
  raise notice 'ok: Backstage terms approved and mapped';

  -- D-102: Substrate's store in its own terms (Wikidata's properties and Substrate's maps), mapped to the packs.
  select string_agg(p, ', ') into missing
  from unnest(array['http://www.wikidata.org/prop/direct/P31', 'http://www.wikidata.org/prop/direct/P279',
                    'http://www.wikidata.org/prop/direct/P527', 'http://www.wikidata.org/prop/direct/P3831',
                    'http://www.wikidata.org/prop/direct/P973', 'http://www.wikidata.org/prop/direct/P585',
                    'http://www.wikidata.org/prop/direct/P2302', 'http://www.wikidata.org/prop/direct/P1793',
                    'http://www.wikidata.org/prop/direct/P2308', 'http://www.wikidata.org/prop/direct/P2305',
                    'http://www.wikidata.org/prop/direct/P2241']
                 || array(select 'https://w3id.org/knowledge-kernel/substrate#' || x from unnest(array[
                    'requiresInterface', 'providesInterface', 'forRole', 'catalogId', 'inCatalog', 'hasGoal',
                    'metric', 'target', 'measurement', 'forGoal', 'verdict', 'against']) x)) p
  where not kernel.is_approved_property(p);
  if missing is not null then
    raise exception 'D-102: Substrate store properties not approved: %', missing;
  end if;
  select count(*) into n from kernel.claim
  where predicate = kernel.expand('skos:closeMatch')
    and subject = 'https://w3id.org/knowledge-kernel/substrate#requiresInterface'
    and object_entity = kernel.expand('kkt:hasRequirement');
  if n <> 1 then
    raise exception 'D-102: substrate:requiresInterface is not mapped to kkt:hasRequirement';
  end if;
  raise notice 'ok: Substrate store terms approved and mapped';

  select count(distinct subject) into n from kernel.claim
  where predicate = kernel.expand('rdf:type') and object_entity = 'http://www.w3.org/ns/sosa/ObservableProperty';
  if n < 6 then
    raise exception 'M2-T1: expected the observable properties, found %', n;
  end if;
  raise notice 'ok: observable properties installed';

  select count(distinct subject) into n from kernel.claim
  where predicate = kernel.expand('rdf:type') and object_entity = kernel.expand('kk:Slot');
  if n <> 43 then
    raise exception 'T3: expected 43 slot entities, found %', n;
  end if;
  raise notice 'ok: 43 slot entities';

  select count(*) into n from kernel.claim c
  where c.change_set in (select id from kernel.change_set where idempotency_key like 'pack:%')
    and not exists (select 1 from kernel.claim_reference r where r.claim_id = c.id);
  if n <> 0 then
    raise exception 'T3: % pack claims without a reference', n;
  end if;
  raise notice 'ok: every pack claim is referenced';

  select count(*) into n from kernel.claim c
  where c.change_set in (select id from kernel.change_set where idempotency_key like 'pack:%')
    and c.attributed_to <> 'urn:kk:agent:pack-loader';
  if n <> 0 then
    raise exception 'T3: % pack claims not attributed to the pack loader', n;
  end if;
  raise notice 'ok: pack claims attributed to the pack loader';
end $$;
select 'T3 PACK CHECKS PASSED' as result;
