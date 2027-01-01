-- Synthetic placeholders only. Each block intentionally rolls back.
BEGIN;
SET LOCAL search_path = align, pg_catalog;
DO $$
DECLARE
    s uuid := gen_random_uuid();
    t uuid := gen_random_uuid();
    c uuid := gen_random_uuid();
    other_class uuid := gen_random_uuid();
    a uuid := gen_random_uuid();
    u uuid := gen_random_uuid();
    v uuid := gen_random_uuid();
    r uuid := gen_random_uuid();
    b uuid := gen_random_uuid();
    p uuid := gen_random_uuid();
    op uuid := gen_random_uuid();
    sample bytea := 'synthetic';
BEGIN
    INSERT INTO school VALUES (s,sample);
    INSERT INTO staff VALUES (s,t,gen_random_uuid(),'teacher',sample,true);
    INSERT INTO section VALUES (s,c,2026,sample),(s,other_class,2026,sample);
    INSERT INTO assignment (school_id,id,section_id,teacher_id) VALUES (s,a,c,t);
    INSERT INTO learner VALUES (s,u,sample,sample,decode(repeat('01',32),'hex'),1),
                               (s,v,sample,sample,decode(repeat('02',32),'hex'),1);
    INSERT INTO enrollment VALUES (s,u,c,u,sample,NULL),(s,v,c,v,sample,NULL);
    INSERT INTO rubric_version VALUES (s,r,sample,now());
    INSERT INTO attempt VALUES (s,b,c,u,a,r,t,now(),now(),sample,NULL,NULL);
    INSERT INTO item_response VALUES (s,gen_random_uuid(),b,1,sample);
    INSERT INTO intervention_plan VALUES (s,p,u,b);
    INSERT INTO plan_revision VALUES (s,gen_random_uuid(),c,u,a,p,1,NULL,sample,now());
    INSERT INTO attempt VALUES
        (s,gen_random_uuid(),c,v,a,r,t,now(),now(),sample,NULL,NULL),
        (s,gen_random_uuid(),c,u,a,r,t,now(),now(),sample,b,sample);
    INSERT INTO attempt VALUES (s,op,c,u,a,r,t,now(),now(),sample,NULL,NULL);
    INSERT INTO plan_revision VALUES (s,gen_random_uuid(),c,u,a,p,2,op,sample,now());
    IF (SELECT count(*) FROM attempt x WHERE x.school_id=s AND NOT EXISTS
        (SELECT 1 FROM attempt y WHERE y.school_id=s AND y.corrects=x.id)) <> 3 THEN
        RAISE EXCEPTION 'incorrect effective assessment count';
    END IF;
    INSERT INTO sync_receipt VALUES (s,op,t,t,sample,sample,1);
    BEGIN
        INSERT INTO learner SELECT school_id,gen_random_uuid(),name_enc,lrn_enc,lrn_lookup,1 FROM learner WHERE id=u;
        RAISE EXCEPTION 'duplicate LRN accepted';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO attempt VALUES (s,gen_random_uuid(),other_class,u,a,r,t,now(),now(),sample,NULL,NULL);
        RAISE EXCEPTION 'wrong class accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO attempt VALUES (s,gen_random_uuid(),c,v,a,r,t,now(),now(),sample,op,sample);
        RAISE EXCEPTION 'different learner correction accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO sync_receipt VALUES (s,op,t,t,sample,sample,2);
        RAISE EXCEPTION 'repeated operation accepted';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    RAISE NOTICE 'Classroom checks passed';
END;
$$;
ROLLBACK;
