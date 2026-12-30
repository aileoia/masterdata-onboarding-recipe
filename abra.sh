# Set any config versions here
# Docs: https://docs.coopcloud.tech/maintainers/handbook/#manage-configs
export ENTRYPOINT_VERSION=v1

# Delete old invites now; the running service does it every hour.
#   abra app cmd <domain> app housekeeping
housekeeping() {
    /abra-entrypoint.sh housekeeping
}

# Copy the database in use to /data/snapshot.sqlite3, as before a backup.
#   abra app cmd <domain> app snapshot
snapshot() {
    /abra-entrypoint.sh snapshot
}
