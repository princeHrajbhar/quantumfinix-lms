-- Runs once, when the crm_pg_data volume is first created.
-- auth/admin_core/notification/media are the CRM services' databases; community_service keeps its
-- tables in assessment_service (its datasource is ASSESSMENT_SERVICE_DB_URL). community_service
-- itself stays empty and exists only because post_installation_data.sql connects to it.
CREATE DATABASE auth_service;
CREATE DATABASE admin_core_service;
CREATE DATABASE notification_service;
CREATE DATABASE media_service;
CREATE DATABASE community_service;
CREATE DATABASE assessment_service;
