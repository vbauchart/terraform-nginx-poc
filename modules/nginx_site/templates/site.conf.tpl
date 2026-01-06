server {
    listen ${listen_port};
    listen [::]:${listen_port};

    server_name ${server_name};

    root ${document_root};
    index ${join(" ", index_files)};

%{ if access_log != null ~}
    access_log ${access_log};
%{ else ~}
    access_log /var/log/nginx/${site_name}_access.log;
%{ endif ~}

%{ if error_log != null ~}
    error_log ${error_log};
%{ else ~}
    error_log /var/log/nginx/${site_name}_error.log;
%{ endif ~}

    location / {
        try_files $uri $uri/ =404;
    }

    # Deny access to hidden files
    location ~ /\. {
        deny all;
    }
%{ if extra_config != "" ~}

    # Extra configuration
    ${indent(4, extra_config)}
%{ endif ~}
}
