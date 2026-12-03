# Manual de instalación de ProFTPD + MariaDB

## 1. Infraestructura AWS

Se utilizan dos instancias Ubuntu.

- FTP: 172.31.33.155
- FTP pública: 100.55.160.62
- MariaDB: 172.31.44.98

## 2. Instalación de MariaDB

En el servidor MariaDB:

```bash
sudo apt update
sudo apt install -y mariadb-server
sudo mysql_secure_installation
```

Instalar la configuración de red:

```bash
sudo cp config/mariadb.cnf /etc/mysql/mariadb.conf.d/60-ftp.cnf
sudo systemctl restart mariadb
```

Generar los hashes de los usuarios:

```bash
openssl passwd -6
```

Editar config/ftpdb.sql sustituyendo la contraseña
de MariaDB y los hashes de los usuarios.

Importar la base de datos:

```bash
sudo mysql < config/ftpdb.sql
```

## 3. Firewall de MariaDB

```bash
sudo ufw allow 22/tcp
sudo ufw allow from 172.31.33.155 to any port 3306 proto tcp
sudo ufw enable
```

En AWS se permite el puerto 3306 exclusivamente
desde 172.31.33.155/32.

## 4. Instalación de ProFTPD

En el servidor FTP:

```bash
sudo apt update
sudo apt install -y mariadb-client
sudo apt install -y proftpd-core proftpd-mod-mysql proftpd-mod-crypto
sudo systemctl stop proftpd
```

Comprobar la conexión con MariaDB:

```bash
mysql --skip-ssl -h 172.31.44.98 -u proftpd -p ftpdb -e 'SHOW TABLES;'
```

## 5. Usuario y grupo del sistema

```bash
sudo groupadd -g 2001 ftpgroup
sudo useradd -u 2001 -g 2001 -d /srv/ftp -s /usr/sbin/nologin -M ftpuser
sudo mkdir -p /srv/ftp
sudo chown ftpuser:ftpgroup /srv/ftp
```

## 6. Acceso anónimo

```bash
sudo useradd -r -g ftpgroup -d /srv/ftp-public -s /usr/sbin/nologin -M ftpguest
sudo mkdir -p /srv/ftp-public
sudo chown root:root /srv/ftp-public
sudo chmod 755 /srv/ftp-public
echo "Bienvenido al servidor FTP" | sudo tee /srv/ftp-public/bienvenida.txt
```

El acceso anónimo es de solo lectura.

## 7. Archivos de configuración

```bash
sudo cp config/proftpd.conf /etc/proftpd/proftpd.conf
sudo cp config/modules.conf /etc/proftpd/modules.conf
sudo cp config/tls.conf /etc/proftpd/tls.conf
sudo install -m 600 config/sql.conf /etc/proftpd/sql.conf
sudo nano /etc/proftpd/sql.conf
```

Sustituir CAMBIAR_CLAVE_BD por la contraseña
del usuario proftpd de MariaDB.

DefaultRoot permite enjaular los usuarios.
PassivePorts establece los puertos 49152-65534.
MasqueradeAddress establece la IP pública.
ServerIdent personaliza el mensaje de bienvenida.

## 8. Cifrado FTPS

```bash
sudo mkdir -p /etc/proftpd/ssl

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout /etc/proftpd/ssl/proftpd.key \
-out /etc/proftpd/ssl/proftpd.crt \
-subj "/CN=100.55.160.62" \
-addext "subjectAltName=IP:100.55.160.62,IP:172.31.33.155"

sudo chmod 600 /etc/proftpd/ssl/proftpd.key
```

La directiva TLSRequired on obliga a utilizar
conexiones cifradas.

## 9. Firewall del servidor FTP

```bash
sudo ufw allow 22/tcp
sudo ufw allow 21/tcp
sudo ufw allow 49152:65534/tcp
sudo ufw enable
```

En los grupos de seguridad AWS se permiten los
puertos 21 y 49152-65534 desde los clientes autorizados.

Para las pruebas internas se permite también
el acceso desde 172.31.44.98/32.

## 10. Arranque del servicio

```bash
sudo proftpd -t
sudo systemctl restart proftpd
sudo systemctl enable proftpd
sudo systemctl status proftpd
```

## 11. Pruebas de funcionamiento

Se utiliza la instancia MariaDB como cliente
porque el ordenador anfitrión no permite
instalar aplicaciones.

Instalar lftp en MariaDB y copiar el certificado
público del servidor FTP a /home/ubuntu/proftpd.crt.
Comprobar previamente que las huellas SHA-256 coinciden.

```bash
sudo apt install -y lftp
lftp
```

Dentro de lftp:

```bash
set ssl:ca-file /home/ubuntu/proftpd.crt
set ssl:verify-certificate yes
set ftp:ssl-force yes
set ftp:ssl-protect-data yes
set ftp:passive-mode yes
set ftp:ignore-pasv-address yes
set ftp:prefer-epsv yes
open -u ana ftp://172.31.33.155:21
ls
```

Pruebas que deben realizarse:

- Autenticación de usuarios virtuales.
- Subida y descarga de archivos.
- Enjaulamiento de usuarios.
- Acceso anónimo de solo lectura.
- Rechazo de conexiones sin TLS.

La conectividad, el arranque del servicio y el
mensaje de bienvenida se han comprobado.
Las pruebas completas de autenticación y
transferencia quedan pendientes.

