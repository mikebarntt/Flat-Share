<?php

declare(strict_types=1);

class PersonaRepository{


public static function getPersonas(): array{

$pdo = Database::getConnection();

$personas = $pdo->query('SELECT * FROM personas')->fetchAll();

return $personas;

}

}