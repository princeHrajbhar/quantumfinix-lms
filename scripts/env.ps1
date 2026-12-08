# Dot-source this file: . .\scripts\env.ps1
# Shiksha Nation CRM runs on its own ports, database and Redis so it never touches the Vacademy stack:
#   Postgres 5434 (crm-postgres)  Redis 6380 (crm-redis)
#   auth 9071  admin-core 9072  media 9075  notification 9076  frontend 5174
# Local-only values. Replace the placeholder keys to enable the matching feature.
$jdk = (Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory | Select-Object -First 1).FullName
$env:JAVA_HOME = $jdk
$mvn = "$env:USERPROFILE\tools\apache-maven-3.9.9\bin"
$env:Path = "$jdk\bin;$mvn;" + $env:Path

$env:SPRING_PROFILES_ACTIVE = 'stage'
$env:environment            = 'local'
# Flyway's transactional lock deadlocks with the CREATE INDEX CONCURRENTLY migrations
$env:SPRING_FLYWAY_POSTGRESQL_TRANSACTIONAL_LOCK = 'false'

# Database
$env:DB_USERNAME = 'postgres'
$env:DB_PASSWORD = 'vacademy123'
$pg = 'jdbc:postgresql://localhost:5434'
$env:AUTH_SERVICE_DB_URL         = "$pg/auth_service"
$env:ADMIN_CORE_SERVICE_DB_URL   = "$pg/admin_core_service"
$env:COMMUNITY_SERVICE_DB_URL    = "$pg/community_service"
$env:ASSESSMENT_SERVICE_DB_URL   = "$pg/assessment_service"
$env:MEDIA_SERVICE_DB_URL        = "$pg/media_service"
$env:NOTIFICATION_SERVICE_DB_URL = "$pg/notification_service"

# Redis
$env:REDIS_HOST = 'localhost'
$env:REDIS_PORT = '6380'

# Inter-service URLs (each service serves /<name>-service/... itself)
$env:AUTH_SERVER_BASE_URL          = 'http://localhost:9071'
$env:ADMIN_CORE_SERVICE_BASE_URL   = 'http://localhost:9072'
$env:COMMUNITY_SERVICE_BASE_URL    = 'http://localhost:9073'
$env:ASSESSMENT_SERVER_BASE_URL    = 'http://localhost:9074'
$env:MEDIA_SERVER_BASE_URL         = 'http://localhost:9075'
$env:MEDIA_SERVICE_BASE_URL        = 'http://localhost:9075'
$env:NOTIFICATION_SERVER_BASE_URL  = 'http://localhost:9076'
$env:AI_SERVICE_BASE_URL           = 'http://localhost:9077'
$env:CLOUD_FRONT_URL               = 'http://localhost:9075/'
$env:TEACHER_PORTAL_CLIENT_URL     = 'http://localhost:5174'

# Internal service-to-service credentials
$env:APP_USERNAME = 'stage'
$env:APP_PASSWORD = 'test'

# Placeholders - features that need these will not work until real values are set
$env:GOOGLE_CLIENT_ID = 'dummy'; $env:GOOGLE_CLIENT_SECRET = 'dummy'
$env:OAUTH_GITHUB_CLIENT_ID = 'dummy'; $env:OAUTH_GITHUB_CLIENT_SECRET = 'dummy'
# SENTRY_DSN is passed as an empty -D flag in start-backend.ps1: assigning '' here would unset it
$env:OPENROUTER_API_KEY = 'dummy'; $env:GEMINI_API_KEY = 'dummy'; $env:YOUTUBE_API_KEY = 'dummy'; $env:UNSPLASH_ACCESS_KEY = 'dummy'
$env:CLOUDFLARE_API_TOKEN = 'dummy'; $env:CLOUDFLARE_ZONE_ID = 'dummy'
$env:S3_AWS_ACCESS_KEY = 'dummy'; $env:S3_AWS_ACCESS_SECRET = 'dummy'; $env:S3_AWS_REGION = 'ap-south-1'
$env:AWS_BUCKET_NAME = 'local-media'; $env:AWS_S3_PUBLIC_BUCKET = 'local-media-public'
$env:AWS_ACCESSKEY = 'dummy'; $env:AWS_SECRETKEY = 'dummy'; $env:AWS_REGION = 'ap-south-1'
$env:SQS_AWS_ACCESS_KEY = 'dummy'; $env:SQS_AWS_SECRET_KEY = 'dummy'; $env:SQS_AWS_REGION = 'ap-south-1'; $env:SQS_REGION = 'ap-south-1'
$env:SQS_ENDPOINT = 'http://localhost:4566'; $env:SES_EVENTS_SQS_URL = 'http://localhost:4566/000000000000/ses-events'; $env:SES_CONFIGURATION_SET = 'local'
$env:MAIL_HOST = 'localhost'; $env:MAIL_PORT = '1025'; $env:AWS_MAIL_USERNAME = 'dummy'; $env:AWS_MAIL_PASSWORD = 'dummy'; $env:SES_SENDER_EMAIL = 'noreply@localhost'
$env:WHATSAPP_ACCESS_TOKEN = 'dummy'; $env:WHATSAPP_ACCESS_TOKEN_VIDYAYATAN = 'dummy'; $env:WHATSAPP_PHONE_NUMBER_ID_VIDYAYATAN = 'dummy'
$env:SCHEDULING_TIME_FRAME = '5'
# auth_service users.id of admin@shikshanation.local; unlocks the platform /super-admin tools.
# This id changes if reset-db.ps1 is run and the account is recreated.
$env:SUPER_ADMIN_USER_IDS = 'a9b05ae1-0dd7-4a93-95d1-10648da63be0'
# No real AWS account locally: the SQS listener otherwise fails notification_service at boot
$env:AWS_SQS_ENABLED = 'false'
