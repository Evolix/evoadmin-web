<VirtualHost 127.0.0.80:UID>
    ServerName DEFAULT

    <IfModule remoteip_module>
         RemoteIPHeader X-Real-IP
         RemoteIPTrustedProxy 127.0.0.1
    </IfModule>

    RequestHeader set X-Real-IP "expr=%{REMOTE_ADDR}"

    # Repertoire principal
    DocumentRoot HOME_DIR/XXX/www/

    # Propriete du repertoire
    <Directory HOME_DIR/XXX/>
        #Options +Indexes +SymLinksIfOwnerMatch
        Options +SymLinksIfOwnerMatch
        AllowOverride AuthConfig Limit FileInfo Indexes
        Require all granted
    </Directory>

    # LOG
    # evite les logs en double si l'on passe par Anubis (on sélectionne le 1er passage, avant Anubis)
    #CustomLog HOME_DIR/XXX/log/access.log combined
    #CustomLog HOME_DIR/XXX/log/access.log combined "expr=-n req_novary('X-Anubis-Action')"
    CustomLog HOME_DIR/XXX/log/access.log combined "expr=-z req_novary('X-Anubis-Action')"
    ErrorLog  HOME_DIR/XXX/log/error.log

    # AWSTATS
    SetEnv AWSTATS_FORCE_CONFIG XXX

    # For Wordpress and other PHP apps that wants to do HTTPS redirection themselves
    SetEnvIf X-Forwarded-Proto https HTTPS=on

    # PHP
