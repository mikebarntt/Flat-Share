<?php

//hacemos la llamada a la clase que incluye la conexion a la BBDD
require_once __DIR__ . '/../src/Core/Database.php';
require_once __DIR__ . '/../src/Repository/SaldoRepository.php';
require_once __DIR__ . '/../src/Repository/PersonaRepository.php';

$pdo = Database::getConnection();





$saldos = SaldoRepository::getSaldos();
require __DIR__ . '/../src/View/saldos.php';

foreach($saldos as $saldo){
    echo $saldo['nombre']." ".$saldo['saldo'].'<br>';
}

$personas = PersonaRepository::getPersonas();



foreach($personas as $persona){
        echo '<h1>Personas</h1>';
echo '<ul>';
foreach ($personas as $persona) {
    echo '<li>' . htmlspecialchars($persona['nombre']) . '</li>';
}
echo '</ul>';
}

