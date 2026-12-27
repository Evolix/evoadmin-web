<VirtualHost *:80 *:443 *:8443 *:8444>
    ServerName SERVERNAME
    #ServerAlias SERVERNAME

    # SSL
    # Apache < 2.4.30 (Jessie, Stretch) va générer une erreur si le fichier
    # désigné sans regex n'existe pas. On contourne ça avec [f] à place de f
    IncludeOptional /etc/apache2-front/ssl/XXX.con[f]

    ProxyPreserveHost On
    UseCanonicalName On

    # evite les logs en double si l'on passe par Anubis (on sélectionne le 1er passage, avant Anubis)
    #CustomLog /var/log/apache2/access.log vhost_combined
    #CustomLog /var/log/apache2/access.log vhost_combined "expr=-n req_novary('X-Anubis-Action')"
    CustomLog /var/log/apache2/access.log vhost_combined "expr=-z req_novary('X-Anubis-Action')"
    ErrorLog /var/log/apache2-front/error.log

    <If "%{CONN_REMOTE_ADDR} != '127.0.0.1'">
        # Evite de contourner Anubis depuis l'extérieur
        RequestHeader unset X-Anubis-Action
       
        # On positionne X-Real-IP: IP qui sera réutilisée par Apache et Anubis
        RequestHeader set "X-Real-IP" "expr=%{REMOTE_ADDR}"
        RequestHeader set "X-Forwarded-Proto" "expr=%{REQUEST_SCHEME}"
        RequestHeader set "X-Http-Version" "expr=%{SERVER_PROTOCOL}"
        RequestHeader set "X-TLS-SNI-Name" "expr=%{SSL_TLS_SNI}"
    </If>

    <IfModule remoteip_module>
        RemoteIPHeader X-Forwarded-For
        RemoteIPTrustedProxy 127.0.0.1
        # Si reverse-proxy extérieur en amont, on ajoutera les IPs ici
        #RemoteIPTrustedProxy 192.0.2.80
        #RemoteIPTrustedProxy 192.0.2.81
    </IfModule>

    ProxyPass / "http://127.0.0.80:UID/"
    ProxyPassReverse / http://127.0.0.80:UID/

    <Proxy "http://127.0.0.80:UID/">
    </Proxy>
</VirtualHost>
