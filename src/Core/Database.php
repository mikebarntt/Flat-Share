<?php

declare(strict_types=1);

class Database {

 // PDO es el tipo de dato de $conexion , y el "?" significa que admite NULL
// como es estatico se declara a nivel de clase (todo lo estatico pertenece a la clase)
  
private static ?PDO $conexion = null;


public static function getConnection(): PDO {

    if(self::$conexion===null){
        //IMPORTANTE 
        // Se lee el archivo donde estan las credenciales de la BBDD y crea un array asoc con ellas
$config = parse_ini_file(__DIR__. '/../../.env'); 

// Se obtiene cada uno de los valores de ese array llamando a sus claves 
$host = $config['DB_HOST'];
$pass = $config['DB_PASS'];
$user = $config['DB_USER'];
$dbname = $config['DB_NAME'];
$charset = $config['DB_CHARSET'];
$port = $config['DB_PORT'];

$dsn = "mysql:host=$host;port=$port;dbname=$dbname;charset=$charset";

// opciones para: 
// el modo ERROR: excepciones , modo FETCH: array asoc , desactivar emulacion de SENTENCIAS PREPARADAS: evita injeccion SQL
$opciones = [PDO::ATTR_ERRMODE   => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,                                                  
            PDO::ATTR_EMULATE_PREPARES   => false     ];

        self::$conexion = new PDO($dsn,$user,$pass,$opciones);
    }
    echo "ok";
    return self::$conexion;


}



}



