<?php

//hacemos la llamada a la clase que incluye la conexion a la BBDD
require_once __DIR__ . '/../src/Core/Database.php';
require_once __DIR__ . '/../src/Repository/SaldoRepositry.php';

$pdo = Database::getConnection();

$personas = $pdo->query('SELECT personaId , nombre FROM personas')->fetchAll();


foreach ($personas as $persona){

    echo '<h1>Personas</h1>';
echo '<ul>';
foreach ($personas as $persona) {
    echo '<li>' . htmlspecialchars($persona['nombre']) . '</li>';
}
echo '</ul>';
}

$saldos = SaldoRepository::getSaldos();

foreach($saldos as $saldo){
    echo $saldo['nombre'].$saldo['saldo'];
}

