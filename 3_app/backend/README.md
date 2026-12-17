# Backend Spring Boot

## Configurare

Creează un fișier `.env` în acest folder, folosind `.env.example` ca model, apoi completează valorile:

- `DB_URL` - URL-ul JDBC pentru Oracle
- `DB_USERNAME` - utilizatorul bazei de date folosit de aplicație
- `DB_PASSWORD` - parola bazei de date

Utilizatorul trebuie să aibă acces la tabelele `treasure_oltp` și dreptul de a executa procedura `treasure_dw.run_etl`.

Pornește backend-ul din acest folder, în terminal. Spring Boot citește automat fișierul `.env`:

```powershell
.\mvnw.cmd spring-boot:run
```

Frontend-ul React rulează la `http://localhost:5173` și redirecționează cererile API către portul `8080`.
