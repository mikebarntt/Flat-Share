<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Saldos del piso</title>
</head>
<body>
    <h1> Saldos del piso</h1>

    <table>
        <thead>
            <tr>
                <th>Persona</th>
                <th>Saldo</th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($saldos as $saldo): ?> <!-- el error de variable no definida es por la ext de intelephense  --> 
                <tr>
                    <td><?= htmlspecialchars($saldo['nombre']) ?></td>
                    <td><?= $saldo['saldo'] ?> €</td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</body>
</html>