-- Export « V2 Projets 2026 pour exports AEDG »
-- Projets avec Date Etape Accepté dans l'année en cours et Raison du statut = Accepté ou Gagné
-- Base PRODUCTION : lecture seule (SELECT uniquement)
WITH lib AS (   -- libellés français de toutes les listes de choix
    SELECT e.LogicalName AS entite, s.AttributeName AS attribut,
           s.AttributeValue AS valeur, s.Value AS libelle
    FROM StringMap s
    JOIN (SELECT DISTINCT ObjectTypeCode, LogicalName FROM MetadataSchema.Entity) e
      ON e.ObjectTypeCode = s.ObjectTypeCode
    WHERE s.LangId = 1036
)
SELECT
    o.OpportunityId                                   AS [(Ne pas modifier) Projet],
    CAST(NULL AS nvarchar(100))                       AS [(Ne pas modifier) Somme de contrôle de la ligne],
    CAST(o.ModifiedOn AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [(Ne pas modifier) Date de modification],
    o.grdf_reference                                  AS [Référence],
    o.Name                                            AS [Désignation du projet],
    l_state.libelle                                   AS [Statut],
    l_status.libelle                                  AS [Raison du statut],
    o.grdf_agenceidName                               AS [Agence],
    o.grdf_code_insee                                 AS [code insee],
    l_fid.libelle                                     AS [Fidélisation],
    l_meca.libelle                                    AS [Mécanique de fidélisation],
    l_segm.libelle                                    AS [Segment de marché],
    l_segd.libelle                                    AS [Segment de dev],
    l_exn.libelle                                     AS [Existant / neuf?],
    o.grdf_total_logements_gaz                        AS [Total Logements Gaz],
    CAST(o.CreatedOn AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [Créé le],
    CAST(o.grdf_date_etape_accepte AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [Date Etape Accepté],
    o.grdf_chiffre_affaire                            AS [Chiffre d’affaires €],
    o.grdf_conso_ref                                  AS [Conso de réf MWh],
    l_chf.libelle                                     AS [Chauffage (Local) (Local)],
    l_ecs.libelle                                     AS [ECS (Local) (Local)],
    l_evp.libelle                                     AS [EVAPDC (Local) (Local)],
    l_emt.libelle                                     AS [Emetteur (Local) (Local)],
    l_gen.libelle                                     AS [Générateur (Local) (Local)],
    moa.grdf_reference                                AS [Référence compte (Maître d’ouvrage (MOA)) (Compte)],
    moa.Name                                          AS [Nom du compte (Maître d’ouvrage (MOA)) (Compte)],
    o.grdf_nombre_total_apparts_chauffage_collectif   AS [Nombre total appart Chauffage collectif],
    o.grdf_nombre_total_apparts_chauffage_individuel  AS [Nombre total appart Chauffage individuel],
    o.grdf_nombre_maisons_individuelle                AS [Nombre Maison individuelle],
    l_nrj.libelle                                     AS [Energie en place],
    o.OwnerIdName                                     AS [Propriétaire du projet],
    o.grdf_responsableidName                          AS [Responsable],
    l_can.libelle                                     AS [Canal de détection],
    o.ParentAccountIdName                             AS [Maître d’ouvrage (MOA)],
    moa.grdf_siret                                    AS [SIRET (Maître d’ouvrage (MOA)) (Compte)],
    CAST(ld.CreatedOn AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [Créé le (Lead d’origine) (Lead)],
    ld.CreatedByName                                  AS [Créé(e) par (Lead d’origine) (Lead)],
    l_dem.libelle                                     AS [Demandeur (Lead d’origine) (Lead)],
    CAST(o.grdf_date_mise_gaz_prevue AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [Date de mise en gaz prévue],
    CAST(o.grdf_date_mise_gaz_reelle AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time' AS datetime)
                                                      AS [Date de mise en gaz réelle],
    CASE o.grdf_branchement_gratuit WHEN 1 THEN 'Oui' WHEN 0 THEN 'Non' END
                                                      AS [Branchement gratuit],
    o.grdf_reference_sirocco                          AS [Référence SIROCCO],
    o.grdf_adresse                                    AS [Adresse],
    o.grdf_ville                                      AS [Ville],
    o.grdf_code_postal                                AS [Code postal],
    o.grdf_date_meg_convenue_client                   AS [Date de MEG convenue avec le client],   -- date seule : pas de conversion
    o.grdf_nombre_appartements                        AS [Nombre d'appartements],
    o.grdf_date_prevue_accord_du_client               AS [Date prévue d'accord client],          -- date seule : pas de conversion
    o.grdf_reference_externe                          AS [Référence Externe],
    o.OriginatingLeadIdName                           AS [Lead d’origine],
    o.CampaignIdName                                  AS [Campagne source],
    o.grdf_total_tonnes_co2_evitees_locaux            AS [Total tonnes de CO2 évitées locaux]
FROM Opportunity o
LEFT JOIN Account    moa ON moa.AccountId    = o.ParentAccountId     -- Maître d'ouvrage
LEFT JOIN Lead       ld  ON ld.LeadId        = o.OriginatingLeadId   -- Lead d'origine
LEFT JOIN grdf_local loc ON loc.grdf_localId = o.grdf_localid        -- Local
-- libellés du Projet
LEFT JOIN lib l_state  ON l_state.entite='opportunity'  AND l_state.attribut='statecode'                   AND l_state.valeur  = o.StateCode
LEFT JOIN lib l_status ON l_status.entite='opportunity' AND l_status.attribut='statuscode'                 AND l_status.valeur = o.StatusCode
LEFT JOIN lib l_fid    ON l_fid.entite='opportunity'    AND l_fid.attribut='grdf_fidelisation'             AND l_fid.valeur    = o.grdf_fidelisation
LEFT JOIN lib l_meca   ON l_meca.entite='opportunity'   AND l_meca.attribut='grdf_mecanique_fidelisation'  AND l_meca.valeur   = o.grdf_mecanique_fidelisation
LEFT JOIN lib l_segm   ON l_segm.entite='opportunity'   AND l_segm.attribut='grdf_segment_marche'          AND l_segm.valeur   = o.grdf_segment_marche
LEFT JOIN lib l_segd   ON l_segd.entite='opportunity'   AND l_segd.attribut='grdf_segment_dev'             AND l_segd.valeur   = o.grdf_segment_dev
LEFT JOIN lib l_exn    ON l_exn.entite='opportunity'    AND l_exn.attribut='grdf_existant_neuf'            AND l_exn.valeur    = o.grdf_existant_neuf
LEFT JOIN lib l_nrj    ON l_nrj.entite='opportunity'    AND l_nrj.attribut='grdf_energie_place'            AND l_nrj.valeur    = o.grdf_energie_place
LEFT JOIN lib l_can    ON l_can.entite='opportunity'    AND l_can.attribut='grdf_canal_detection'          AND l_can.valeur    = o.grdf_canal_detection
-- libellés du Local
LEFT JOIN lib l_chf ON l_chf.entite='grdf_local' AND l_chf.attribut='grdf_chauffage'  AND l_chf.valeur = loc.grdf_chauffage
LEFT JOIN lib l_ecs ON l_ecs.entite='grdf_local' AND l_ecs.attribut='grdf_ecs'        AND l_ecs.valeur = loc.grdf_ecs
LEFT JOIN lib l_evp ON l_evp.entite='grdf_local' AND l_evp.attribut='grdf_evapdc'     AND l_evp.valeur = loc.grdf_evapdc
LEFT JOIN lib l_emt ON l_emt.entite='grdf_local' AND l_emt.attribut='grdf_emetteur'   AND l_emt.valeur = loc.grdf_emetteur
LEFT JOIN lib l_gen ON l_gen.entite='grdf_local' AND l_gen.attribut='grdf_generateur' AND l_gen.valeur = loc.grdf_generateur
-- libellé du Lead
LEFT JOIN lib l_dem ON l_dem.entite='lead' AND l_dem.attribut='grdf_demandeur' AND l_dem.valeur = ld.grdf_demandeur
WHERE (o.grdf_date_etape_accepte AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time')
          >= DATEFROMPARTS(YEAR(GETDATE()), 1, 1)
  AND (o.grdf_date_etape_accepte AT TIME ZONE 'UTC' AT TIME ZONE 'Romance Standard Time')
          <  DATEFROMPARTS(YEAR(GETDATE()) + 1, 1, 1)
  AND o.StatusCode IN (996270001, 4)          -- Accepté, Gagné
ORDER BY o.Name;
