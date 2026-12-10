<?php

declare(strict_types=1);

class SaldoRepository{

    
public static function getSaldos(): array {

$pdo = Database::getConnection(); 
$saldos = $pdo->query('SELECT * FROM saldos')->fetchAll();

return $saldos;


}
  


}