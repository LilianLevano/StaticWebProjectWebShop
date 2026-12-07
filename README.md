# Examen Project Static Web: Telify

Telify is een webshop gemaakt enkel met HTML en CSS. 
Het biedt een aantal producten, met elk een specifieke pagina met verschillende afbeeldingen en karakteristieken.
Het site is volledig responsive en kan op mobiele devices gebruikt worden.  
De webshop wordt geserveerd door nginx in een Docker-container, achter een Cloudflare Tunnel (zie [Docker en online zetten](#docker-en-online-zetten)).

## Plan van aanpak

### **Maandag**
- **Namiddag**
  - Basisstructuur van de homepage maken
- **Avond**
  - Basis design van de homepage maken

### **Dinsdag**
- **Voormiddag**
  - Basisstructuur van subpagina’s voor specifieke producten
- **Namiddag**
  - Basis design van de subpagina’s voor specifieke producten
- **Avond**
  - Media queries voor de hele website maken

### **Woensdag**
- **Voormiddag**
  - Voor elke beschikbare producten (6) een subpagina aanpassen met verschillende reviews, info’s en beelden
- **Namiddag & Avond**
  - Commentaar toevoegen aan de HTML en CSS van de hele website

### **Donderdag**
- **Voormiddag**
  - Laatste details toevoegen, responsiveness checken
  - Commentaar toevoegen aan de HTML en CSS van de backend

## Externe bronnen

Chat-GPT werd gebruikt tijdens het maken van dit project.  

- Chat-GPT werd enkel gebruikt voor:
  - het maken van de logo
  - kleine fixes (zoals een media querry die niet werkt door de specificiteit van een classe)
  - tips te krijgen over hoe ik een specifieke design kan maken in CSS
  - tips over het gebruiken van verschillende kleuren met elkaar
  - voorbeelden van reviews, karakteristieken en prijzen van smartphones te krijgen om het procesus te versnellen.    

**Geen enkele stuk HTML- of CSS-code van de webshop werd gegenereerd door AI.**  

**De Docker-bestanden werden wel gegenereerd door AI:** `Dockerfile`, `docker-compose.yml` en `.dockerignore`, net als de sectie [Docker en online zetten](#docker-en-online-zetten) van deze README.  

**Unsplash** werd gebruikt om copyright-free beelden te gebruiken voor alle producten.  
**Canva** werd gebruikt om de grootte van de verschillende afbeeldingen makkelijk te controleren en toe te voegen aan het project.  
**Google Icons en Fonts** werd gebruikt voor de verschillende icoontjes (svg) en fonts (Roboto) 

## Instructies

- Op de homepage, in de "check out" sectie staat er een "Dat wil ik zien!" button. Deze button werkt en stuurt u naar een pagina van het meest recente product.
- Op de homepage, elke product in de "grid" heeft een "meer details" product. Deze button werkt en stuurt u naar de pagina van deze product.
- Op de homepage, de (main) navigatie werkt en stuurt u naar de verschillende onderdelen van de pagina. Deze zelfde main navigatie zit ook op de subpagina's, maar sturen u gewoon op de homepage en niet specifiek naar zijn onderdelen
- Op de homepage heeft elke product en review een kleine effect wanneer het wordt gehovered
- De backend is niet responsief. Het kan breken op kleinere schermen.
- Op de backend, in de categorie "Actie" in de table, de groene knop edit werkt en stuurt u naar een HTML pagina om een product te "wijzigen".

## Docker en online zetten

De website draait in productie in een Docker-container. Er is geen build-stap: nginx serveert de HTML- en CSS-bestanden zoals ze zijn.

| Bestand | Rol |
|---|---|
| `Dockerfile` | Image op basis van `nginxinc/nginx-unprivileged:alpine`. Kopieert enkel de map `frontend/` en bevat de nginx-configuratie. |
| `docker-compose.yml` | Start de service `telify`, zonder gepubliceerde poort, achter de centrale `cloudflared` van de server. |
| `.dockerignore` | Houdt `backend/`, `.git`, `.idea`, de Markdown-bestanden en de Docker-bestanden zelf buiten de image. |

**Let op:** enkel de webshop (`frontend/`) staat online. De backend (admin-pagina's) zit niet in de image.

### Lokaal testen

```bash
docker build -t telify .
docker run --rm -p 8080:8080 telify
```

De site is dan bereikbaar op http://localhost:8080.

### Op de server

```bash
docker compose up -d --build
```

- De container publiceert geen enkele poort: enkel `cloudflared` bereikt hem, via het Docker-netwerk `telify_default`.
- De centrale `cloudflared`-container moet ook op dat netwerk zitten (als extern netwerk in zijn eigen `docker-compose.yml`, of met `docker network connect telify_default <naam-van-de-cloudflared-container>`).
- Route in de Cloudflare Tunnel: `http://telify:8080`.

### Beveiliging en performantie

- nginx draait zonder root-rechten en luistert op poort 8080.
- De container is read-only (enkel `/tmp` is beschrijfbaar), zonder Linux-capabilities (`cap_drop: ALL`) en met `no-new-privileges`.
- Security headers op elke response: Content-Security-Policy, X-Content-Type-Options, X-Frame-Options, Referrer-Policy, Permissions-Policy en Cross-Origin-Opener-Policy. HSTS wordt enkel gestuurd wanneer de bezoeker via HTTPS (Cloudflare) binnenkomt.
- Het echte IP-adres van de bezoeker wordt uit `CF-Connecting-IP` gelezen, voor de logs.
- Verborgen bestanden (`.git`, `.env`…) geven altijd een 404.
- Cache: afbeeldingen en icoontjes worden een week bewaard; HTML en CSS worden bij elk bezoek opnieuw gecontroleerd (`no-cache`), zodat een update meteen zichtbaar is.
- Gzip-compressie voor HTML, CSS en SVG.
- Een healthcheck controleert elke 30 seconden of de site antwoordt.

## Commentaar
 
Commentaar werd toegevoegd aan de verschillende bestanden in deze project.  
In index.html, de homepage, is er commentaar voor elk groot stuk blok. Deze commentaar geldt enkel voor dit bestand.  


In fairphone.html werd er ook commentaar toegevoegd, en deze is geldig voor alle subpagina's van producten (dus: fairphone.html, galaxyS24.html, googlepixel8.html, iphone17.html, oneplus.html, xiaomi14.html, zFold.html)

In admin.html werd er commentaar toegevoegd, die enkel voor dit bestand geldig is.


In productToeVoegen.html werd er commentaar toegevoegd, en deze is ook geldig voor productWijzigen.

## Auteur

- Lilian Levano
- Eerstejaarsstudent in het Graduaat in het Programmeren
