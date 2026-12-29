# Read-only GUI definitions. Menu and field lists contain only space-separated
# CLI identifiers on one line. User input always stays in the action's arrays.

# Dialog dimensions in terminal cells. Zero dimensions use dialog's autosizing.
declare -ir GUI_MENU_WIDTH=72 GUI_MENU_MAX_HEIGHT=12 GUI_FORM_MAX_HEIGHT=10
declare -ir GUI_FIELD_LABEL_WIDTH=34 GUI_INPUT_WIDTH=60 GUI_RANGE_WIDTH=48
declare -ir GUI_FILE_WIDTH=66 GUI_FILE_HEIGHT=14 GUI_DELETE_WIDTH=64

# Main menu keys are PRODUCT:DEPLOYMENT_MODE. Both may be empty before init.
declare -Ar GUI_MAIN_MENUS=(
    [:]='init versions gui-help'
    [security-intelligence:]='deployment versions network logging monitor certificates gui-help'
    [enterprise-container:]='deployment versions network logging monitor feed certificates gui-help'
    [enterprise-container:scan]='deployment versions network logging monitor feed certificates services scanners gui-help'
    [enterprise-container:openvasd]='deployment versions network logging monitor feed gui-help'
)

# Initialization and change menus share the same ordered field lists.
declare -ar GUI_NETWORK_FIELDS=(ingress-listen-{addr,addr-ipv6,port} bridge-{ingress,backends}-subnet-{ipv4,ipv6})
declare -ar GUI_PROXY_FIELDS=(bridge-vi-proxy-subnet-{ipv4,ipv6})
declare -ar GUI_SERVICE_FIELDS=(agent-enable gvm-api-enable gmp-sshd-enable openvas-gmp-sshd-listen-{addr,addr-ipv6,port})
declare -ar GUI_LOGGING_FIELDS=(logging-backend logging-backend-json-file-max-{size,file})

# Initialization prepends the chosen credentials to the required fields.
# Use the resolved product:mode so the wizard and saved workspaces agree.
declare -ar GUI_CREDENTIAL_OPTIONS=(license-file oci)
declare -Ar GUI_CREDENTIAL_FIELDS=(
    [license-file]='license-file'
    [oci]='oci-client-cert oci-client-key'
)
declare -Ar GUI_INIT_REQUIRED=(
    [enterprise-container:scan]='feed-key domain-name domain-ip'
    [enterprise-container:openvasd]='feed-key cn-openvasd openvasd-client-ca openvasd-server-cert openvasd-server-key'
    [security-intelligence:]='domain-name'
)
declare -ar GUI_INIT_FEED_FIELDS=(feed-mode feed-sync-hour ccert-mode)
declare -ar GUI_INIT_SCAN_FIELDS=(admin-password ingress-agent-control-cert ingress-agent-control-key "${GUI_SERVICE_FIELDS[@]}")
declare -ar GUI_INIT_NETWORK_FIELDS=(docker-oci "${GUI_NETWORK_FIELDS[@]}")
declare -ar GUI_INIT_INGRESS_FIELDS=(ingress-server-cert ingress-server-key)
declare -Ar GUI_INIT_OPTIONAL=(
    [enterprise-container:scan]="${GUI_INIT_FEED_FIELDS[*]} ${GUI_INIT_SCAN_FIELDS[*]} ${GUI_INIT_INGRESS_FIELDS[*]}\
        ${GUI_INIT_NETWORK_FIELDS[*]} ${GUI_LOGGING_FIELDS[*]}"
    [enterprise-container:openvasd]="${GUI_INIT_FEED_FIELDS[*]} ${GUI_INIT_NETWORK_FIELDS[*]} ${GUI_LOGGING_FIELDS[*]}"
    [security-intelligence:]="metafeed-cert metafeed-key ${GUI_INIT_INGRESS_FIELDS[*]}\
        ${GUI_INIT_NETWORK_FIELDS[*]} ${GUI_PROXY_FIELDS[*]} ${GUI_LOGGING_FIELDS[*]}"
)

# A section:mode entry replaces the base list when the order differs.
# Extensions below append extra actions for a particular mode or product.
declare -Ar GUI_MENUS=(
    [deployment]='run down init down-volumes'
    [versions]='list-local-versions list-versions update'
    [network]="change-domain-name ${GUI_NETWORK_FIELDS[*]/#/change-}"
    [network:scan]="change-domain-name change-domain-ip ${GUI_NETWORK_FIELDS[*]/#/change-}"
    [network:openvasd]="${GUI_NETWORK_FIELDS[*]/#/change-}"
    [logging]="${GUI_LOGGING_FIELDS[*]/#/change-}"
    [certificates]='update-ingress-certs'
    [services]="change-admin-password ${GUI_SERVICE_FIELDS[*]/#/change-}"
    [feed]='force-feed-sync change-feed-sync-hour'
    [scanners]='get-openvasds add-openvasd del-openvasd create-openvasd-certs create-openvasd-cert-tar create-openvasd-tar'
    [monitor]='ps logs support-pkg'
)
declare -Ar GUI_MENU_EXTENSIONS=(
    [deployment:openvasd]='init-openvasd-tar'
    [certificates:scan]='update-ingress-agent-control-certs'
    [network:security-intelligence]="${GUI_PROXY_FIELDS[*]/#/change-}"
)

declare -Ar GUI_LABELS=(
    [init]='Initialize deployment' [run]='Start / redeploy' [down]='Stop deployment'
    [down-volumes]='Stop and DELETE volumes' [versions]='Versions and updates'
    [list-versions]='List remote versions' [list-local-versions]='List local versions'
    [update]='Download a version' [ps]='Deployment status' [logs]='View logs'
    [support-pkg]='Create support package' [monitor]='Monitoring and support'
    [services]='Services and authentication' [scanners]='OpenVASD management'
    [init-openvasd-tar]='Set up Docker credentials from extracted archive'
    [get-openvasds]='List registered scanners' [add-openvasd]='Register scanner'
    [del-openvasd]='Remove scanner' [create-openvasd-certs]='Create scanner certificates'
    [create-openvasd-cert-tar]='Create certificate archive'
    [create-openvasd-tar]='Create deployment archive'
    [update-ingress-certs]='Replace ingress certificates'
    [update-ingress-agent-control-certs]='Replace Agent Control certificates'
    [change-admin-password]='Change administrator password'
    [change-feed-sync-hour]='Change synchronization hour'
    [force-feed-sync]='Force synchronization' [gui-help]='Help'
    [enterprise-container]='Enterprise Container' [security-intelligence]='Security Intelligence'
    [openvasd]='OpenVASD' [cn-openvasd]='Scanner hostname' [openvasd-uuid]='Scanner UUID'
    [openvasd-port]='Scanner port' [openvasd-tar-with-images]='Include Docker images'
    [openvasd-load-images-from-tar]='Load images from archive'
    [docker-oci]='Install Docker credentials (sudo)' [ccert-mode]='Client certificate mode'
    [license-file]='License file (.toml)' [feed-key]='Feed key (.Base64)'
    [domain-ip]='Domain IP' [agent-enable]='Enable agents' [gvm-api-enable]='Enable GVM API'
    [gmp-sshd-enable]='Enable GMP SSHD' [stage]='Registry stage'
    [logging-backend-json-file-max-size]='JSON log rotation size'
    [logging-backend-json-file-max-file]='JSON log file count'
    [manual]='Enter version manually' [oci]='OCI certificate and key'
)

# change-X requires X by convention. The initialization wizard builds its
# fields after choosing a product, deployment mode and credential source.
declare -Ar GUI_REQUIRED_ARGS=(
    [update-ingress-certs]='ingress-server-cert ingress-server-key'
    [update-ingress-agent-control-certs]='ingress-agent-control-cert ingress-agent-control-key'
    [create-openvasd-certs]='cn-openvasd'
    [create-openvasd-cert-tar]='cn-openvasd'
    [create-openvasd-tar]='cn-openvasd'
    [add-openvasd]='cn-openvasd openvasd-port'
    [del-openvasd]='openvasd-uuid'
)
declare -Ar GUI_OPTIONAL_ARGS=(
    [init-openvasd-tar]='docker-oci'
    [list-versions]='stage' [update]='stage version'
    [run]='version' [run:openvasd]='version openvasd-port openvasd-load-images-from-tar'
    [down]='version' [down-volumes]='version' [ps]='version'
    [logs]='version service-name' [support-pkg]='version encrypt'
    [update-ingress-certs]='redeploy version'
    [update-ingress-agent-control-certs]='redeploy version'
    [force-feed-sync]='version follow-logs'
    [change-feed-sync-hour]='version follow-logs'
    [create-openvasd-tar]='version openvasd-tar-with-images'
    [change-domain-name]='version' [change-domain-ip]='version'
)
declare -Ar GUI_BUTTONS=(
    [init]=Initialize [list-versions]=List [update]=Download [run]=Start
    [down]=Continue [down-volumes]=Continue [ps]=Continue [logs]=Show [support-pkg]=Export
)
declare -Ar GUI_NOTES=(
    [default]='Edit an option or continue with the defaults.'
    [change]='Save this setting, then use Start / redeploy to apply it.'
    [init]='Existing settings are preserved. Leave optional fields blank for defaults. Supply certificate and key files together.'
    [support-pkg]='\Zb\Z3Diagnostics may contain sensitive data.\Zn Encryption failure retains the plaintext archive.'
    [update-ingress-certs]='Enable redeployment to select a version and activate the certificates now.'
    [update-ingress-agent-control-certs]='Enable redeployment to select a version and activate the certificates now.'
    [force-feed-sync]='This restarts feed synchronization.'
    [change-feed-sync-hour]='This restarts feed synchronization.'
    [create-openvasd-tar]='\Zb\Z3This archive contains private keys and credentials.\Zn Store it securely.'
    [change-domain-name]='\Zb\Z3Saving this change immediately redeploys the application.\Zn'
    [change-domain-ip]='\Zb\Z3Saving this change immediately redeploys the application.\Zn'
    [change-admin-password]='Change the administrator password in gvmd.'
)

# Unlisted fields use text input. Selection widgets refer only to trusted
# option arrays defined here or in global.sh.
# shellcheck disable=SC2034 # Referenced by name through GUI_FIELD_OPTIONS.
declare -ar GUI_STAGE_OPTIONS=(production dev integration testing staging)
# shellcheck disable=SC2034 # Referenced by name through GUI_FIELD_OPTIONS.
declare -ar GUI_BOOLEAN_OPTIONS=(true false)
declare -ar GUI_YES_NO_OPTIONS=(yes no)
declare -Ar GUI_FIELD_OPTIONS=(
    [product]=PRODUCT_OPTIONS [deployment-mode]=DEPLOYMENT_MODE_OPTIONS
    [stage]=GUI_STAGE_OPTIONS [logging-backend]=LOGGING_BACKEND_OPTIONS
    [feed-mode]=FEED_MODE_OPTIONS [ccert-mode]=CCERT_MODE_OPTIONS
    [agent-enable]=GUI_BOOLEAN_OPTIONS [gvm-api-enable]=GUI_BOOLEAN_OPTIONS
    [gmp-sshd-enable]=GUI_BOOLEAN_OPTIONS
)
declare -Ar GUI_FIELD_TYPES=(
    [admin-password]=password [version]=version [feed-sync-hour]=hour
    [domain-name]=hostname [cn-openvasd]=hostname [domain-ip]=ip
    [ingress-listen-port]=port [openvasd-port]=port [openvas-gmp-sshd-listen-port]=port
    [ingress-listen-addr]=ipv4 [openvas-gmp-sshd-listen-addr]=ipv4
    [ingress-listen-addr-ipv6]=ipv6 [openvas-gmp-sshd-listen-addr-ipv6]=ipv6
    [bridge-ingress-subnet-ipv4]=cidr [bridge-ingress-subnet-ipv6]=cidr
    [bridge-backends-subnet-ipv4]=cidr [bridge-backends-subnet-ipv6]=cidr
    [bridge-vi-proxy-subnet-ipv4]=cidr [bridge-vi-proxy-subnet-ipv6]=cidr
    [license-file]=file [feed-key]=file [oci-client-cert]=file [oci-client-key]=file
    [metafeed-cert]=file [metafeed-key]=file [ingress-server-cert]=file [ingress-server-key]=file
    [ingress-agent-control-cert]=file [ingress-agent-control-key]=file
    [openvasd-client-ca]=file [openvasd-server-cert]=file [openvasd-server-key]=file
    [docker-oci]=flag [redeploy]=flag [encrypt]=flag [follow-logs]=flag
    [openvasd-tar-with-images]=flag [openvasd-load-images-from-tar]=flag
)
declare -Ar GUI_DEFAULTS=(
    [version]=latest [stage]=production [docker-oci]=no [redeploy]=no
    [encrypt]=no [follow-logs]=no [openvasd-tar-with-images]=no [openvasd-load-images-from-tar]=no
)
declare -Ar GUI_SETTING_NAMES=([feed-sync-hour]=GREENBONE_FEED_SYNC_JOB_HOUR)
declare -Ar GUI_VERSION_SOURCES=([default]=local [update]=remote)
declare -Ar GUI_FILE_EXTENSIONS=([license-file]=.toml [feed-key]=.Base64)
# Ordered certificate/key pairs use the same prefix for both CLI fields.
declare -ar GUI_FIELD_PAIRS=(ingress-server ingress-agent-control metafeed)
# Each action:field requires one exact field=value match to display and submit.
declare -Ar GUI_FIELD_DEPENDENCIES=(
    [update-ingress-certs:version]='redeploy=yes'
    [update-ingress-agent-control-certs:version]='redeploy=yes'
)

# Missing flag mappings intentionally emit no argument for that choice.
declare -Ar GUI_TRUE_FLAGS=(
    [docker-oci]=--init-docker-oci [redeploy]=--update-ingress-cert-redeploy
    [encrypt]=--encrypt [openvasd-tar-with-images]=--openvasd-tar-with-images
    [openvasd-load-images-from-tar]=--openvasd-load-images-from-tar
)
declare -Ar GUI_FALSE_FLAGS=(
    [docker-oci]=--skip-docker-oci [redeploy]=--skip-update-ingress-cert-redeploy
    [follow-logs]=--feed-sync-force-no-log
)
declare -Ar GUI_CONFIRMATIONS=([down]=yesno [down-volumes]=delete [del-openvasd]=scanner)
declare -Ar GUI_CONFIRMATION_MESSAGES=(
    [down]='Stop the deployment and retain its volumes?'
    [down-volumes]='\Zb\Z1Permanent data loss:\Zn stop and remove Docker volumes. Type DELETE to confirm.'
    [del-openvasd]='\Zb\Z1Remove scanner\Zn'
)
