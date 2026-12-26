{
  config,
  lib,
  pkgs,
  ...
}: {
  services.caddy = {
    group = "users";
    enable = true;

    extraConfig = ''
      (tls_policy) {
        tls {
          protocols tls1.2 tls1.3
        }
      }

      (secure_headers) {
        header {
          Strict-Transport-Security "max-age=31536000; includeSubDomains; preload"
          X-Content-Type-Options "nosniff"
          X-Frame-Options "SAMEORIGIN"
          Referrer-Policy "strict-origin-when-cross-origin"
          -Server
        }
      }
    '';

    virtualHosts = {
      "bryggjakt.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8014 {
            lb_try_duration 30s
          }
        '';
      };
    };
  };
}
