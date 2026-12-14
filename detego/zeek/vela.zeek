# Vela site policy for Zeek. Loaded instead of local.zeek.
# JSON logs (easy for vela-shipper), the standard protocol analyzers, and
# the default policy scripts that teach well (scan notices, SSH guessing).
@load base/protocols/conn
@load base/protocols/dns
@load base/protocols/http
@load base/protocols/ssl
@load base/protocols/ssh
@load base/frameworks/notice
@load policy/protocols/ssh/detect-bruteforcing
@load policy/protocols/http/detect-sql-injection

redef LogAscii::use_json = T;
redef LogAscii::json_timestamps = JSON::TS_ISO8601;
# Standalone: Zeek does not rotate; logrotate (installed by vela-install.sh) trims the files.
redef Log::default_rotation_interval = 0 secs;
# The lab is small: a few guesses are enough to teach the notice.
redef SSH::password_guesses_limit = 10;
redef HTTP::sqli_requests_threshold = 3;
