CREATE USER treasure_hunt IDENTIFIED BY oracle_password;

GRANT CONNECT, RESOURCE TO treasure_hunt;
GRANT CREATE VIEW TO treasure_hunt;
GRANT CREATE TABLE TO treasure_hunt;
GRANT CREATE PROCEDURE TO treasure_hunt;
GRANT CREATE TRIGGER TO treasure_hunt;

ALTER USER treasure_hunt QUOTA UNLIMITED ON USERS;