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
      "hotels.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8001

          handle_path /static/* {
            root * /srv/hotels.dunderrrrrr.se/data
            file_server
          }'';
      };

      "david.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers

          basic_auth {
            david $2a$14$qV2MKnMSJupagDhIlk/QlOvzuJE2xaHustXP8AvARQJCOWwLHAjjq
          }
          reverse_proxy 127.0.0.1:5555

          handle_path /static/* {
            root * /home/david/davidddddd/static
            file_server
          }
        '';
      };

      "swarje.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8002
          file_server
        '';
      };

      "bryggjakt.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8014 {
            lb_try_duration 30s
          }
        '';
      };

      "huslogg.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8004
          file_server
        '';
      };
      "wcwp.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8009
          file_server
        '';
      };
      "brygglogg.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          redir https://bryggis.se{uri} permanent
        '';
      };
      "bryggis.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8011
          file_server
        '';
      };
      "c.bryggis.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8888
          file_server
        '';
      };
      "domänfluff.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8012
          file_server
        '';
      };
      "staeder.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8013
          file_server
        '';
      };
      "umami.dunderrrrrr.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          reverse_proxy 127.0.0.1:8015
        '';
      };
      "rosamjolk.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          redir https://chat.rosamjolk.se{uri} permanent
        '';
      };
      "rosamjölk.se" = {
        extraConfig = ''
          import tls_policy
          import secure_headers
          redir https://chat.rosamjolk.se{uri} permanent
        '';
      };
      "http://chat.rosamjolk.se" = {
        extraConfig = ''
          log {
            output discard
          }
          # handle blocks: Caddy runs `redir` before `reverse_proxy`, so without
          # them the ACME challenge gets 301'd to https and renewal fails.
          handle /.well-known/acme-challenge/* {
            reverse_proxy 127.0.0.1:8402
          }
          handle {
            redir https://{host}{uri} 301
          }
        '';
      };

      "chat.rosamjolk.se" = {
        extraConfig = ''
          import tls_policy
          log {
            output discard
          }
          reverse_proxy /new 127.0.0.1:8403
          file_server {
            root /var/lib/deltachat/www
          }
        '';
      };
    };
  };
}
