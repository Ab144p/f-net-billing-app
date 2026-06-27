<?php
function autoCloseExpiredSessions(PDO $conn)
{
    date_default_timezone_set("Asia/Jakarta");

    $stmt = $conn->prepare("
        SELECT 
            s.id,
            s.bookingId,
            s.computerId,
            s.startTime,
            s.durasiPaketMenit,
            c.hargaPerJam
        FROM sessions s
        INNER JOIN computers c ON s.computerId = c.id
        WHERE s.status = 'Aktif'
          AND s.durasiPaketMenit > 0
    ");

    $stmt->execute();
    $sessions = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $closedCount = 0;
    $now = new DateTime();

    foreach ($sessions as $session) {
        $startTime = new DateTime($session["startTime"]);
        $durasiPaketMenit = (int) $session["durasiPaketMenit"];

        $endLimit = clone $startTime;
        $endLimit->modify("+{$durasiPaketMenit} minutes");

        if ($now >= $endLimit) {
            $seconds = $now->getTimestamp() - $startTime->getTimestamp();
            $durasiMenit = (int) ceil($seconds / 60);

            if ($durasiMenit <= 0) {
                $durasiMenit = 1;
            }

            $menitTagihan = max($durasiMenit, $durasiPaketMenit);
            $hargaPerJam = (float) $session["hargaPerJam"];
            $totalHarga = ($hargaPerJam / 60) * $menitTagihan;
            $endTime = date("Y-m-d H:i:s");

            $updateSession = $conn->prepare("
                UPDATE sessions
                SET 
                    endTime = ?,
                    durasiMenit = ?,
                    totalHarga = ?,
                    status = 'Selesai'
                WHERE id = ?
            ");

            $updateSession->execute([
                $endTime,
                $durasiMenit,
                $totalHarga,
                $session["id"]
            ]);

            $updateComputer = $conn->prepare("
                UPDATE computers
                SET status = 'Tersedia'
                WHERE id = ?
            ");

            $updateComputer->execute([
                $session["computerId"]
            ]);

            if ($session["bookingId"] !== null && $session["bookingId"] != 0) {
                $updateBooking = $conn->prepare("
                    UPDATE bookings
                    SET status = 'Selesai'
                    WHERE id = ?
                ");

                $updateBooking->execute([
                    $session["bookingId"]
                ]);
            }

            $closedCount++;
        }
    }

    $syncAvailablePc = $conn->prepare("
        UPDATE computers c
        SET c.status = 'Tersedia'
        WHERE c.status = 'Dipakai'
          AND NOT EXISTS (
              SELECT 1 
              FROM sessions s
              WHERE s.computerId = c.id
                AND s.status = 'Aktif'
          )
    ");
    $syncAvailablePc->execute();

    $syncUsedPc = $conn->prepare("
        UPDATE computers c
        SET c.status = 'Dipakai'
        WHERE c.status != 'Maintenance'
          AND EXISTS (
              SELECT 1 
              FROM sessions s
              WHERE s.computerId = c.id
                AND s.status = 'Aktif'
          )
    ");
    $syncUsedPc->execute();

    return $closedCount;
}
?>