<?php
// /srv/web1/www/index.php
// Affichage des tables clients depuis MariaDB et PostgreSQL via PDO
// Université de Bourgogne — SR2 2025/2026
//
// Prérequis : apt install php-mysql php-pgsql

// ============================================================
// Connexion et affichage depuis MariaDB
// ============================================================
echo "<h2>Connexion à MariaDB</h2>";

try {
    $pdo_mysql = new PDO(
        "mysql:host=localhost;dbname=db_user1",
        "user1",
        "<MOT_DE_PASSE>"   // Remplacer par le vrai mot de passe
    );
    $pdo_mysql->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $stmt = $pdo_mysql->query("SELECT * FROM clients");
    echo "<table border='1'><tr><th>ID</th><th>Nom</th><th>Email</th></tr>";
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        echo "<tr>
                <td>{$row['id']}</td>
                <td>{$row['nom']}</td>
                <td>{$row['email']}</td>
              </tr>";
    }
    echo "</table>";

} catch (PDOException $e) {
    echo "Erreur MariaDB : " . $e->getMessage();
}

// ============================================================
// Connexion et affichage depuis PostgreSQL
// ============================================================
echo "<h2>Connexion à PostgreSQL</h2>";

try {
    $pdo_pgsql = new PDO(
        "pgsql:host=localhost;dbname=db_user1",
        "user1",
        "<MOT_DE_PASSE>"   // Remplacer par le vrai mot de passe
    );
    $pdo_pgsql->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $stmt = $pdo_pgsql->query("SELECT * FROM clients");
    echo "<table border='1'><tr><th>ID</th><th>Nom</th><th>Email</th></tr>";
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        echo "<tr>
                <td>{$row['id']}</td>
                <td>{$row['nom']}</td>
                <td>{$row['email']}</td>
              </tr>";
    }
    echo "</table>";

} catch (PDOException $e) {
    echo "Erreur PostgreSQL : " . $e->getMessage();
}
?>
