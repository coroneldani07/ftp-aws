CREATE DATABASE ftpdb CHARACTER SET utf8mb4;

USE ftpdb;

CREATE TABLE ftpusers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    userid VARCHAR(32) NOT NULL UNIQUE,
    passwd VARCHAR(128) NOT NULL,
    uid INT NOT NULL DEFAULT 2001,
    gid INT NOT NULL DEFAULT 2001,
    homedir VARCHAR(255) NOT NULL,
    shell VARCHAR(32) NOT NULL DEFAULT '/bin/false',
    enabled TINYINT(1) NOT NULL DEFAULT 1,
    login_count INT NOT NULL DEFAULT 0,
    last_login DATETIME NULL
);

CREATE USER 'proftpd'@'172.31.33.155'
IDENTIFIED BY 'CAMBIAR_CLAVE_BD';

GRANT SELECT, UPDATE ON ftpdb.ftpusers
TO 'proftpd'@'172.31.33.155';

FLUSH PRIVILEGES;

-- Sustituir los marcadores por hashes generados con openssl passwd -6
INSERT INTO ftpusers (userid, passwd, homedir)
VALUES
('ana', 'HASH_ANA', '/srv/ftp/ana'),
('luis', 'HASH_LUIS', '/srv/ftp/luis');
