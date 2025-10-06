<?php
namespace App\Controllers;

use App\Helpers\Response;

final class ResultsController extends BaseController
{
    public function totals(array $params): void
    {
        $event_id = (int)$params['event_id'];
        $stmt = $this->db->prepare('SELECT candidate_id, COUNT(*) AS votes FROM votes WHERE event_id = ? GROUP BY candidate_id ORDER BY candidate_id');
        $stmt->execute([$event_id]);
        $totals = $stmt->fetchAll();

        // También devolvemos los nombres de los candidatos
        $names = $this->db->prepare('SELECT id, nombre FROM candidates WHERE event_id = ? ORDER BY id');
        $names->execute([$event_id]);
        $cands = $names->fetchAll();
        Response::json(['event_id' => $event_id, 'totals' => $totals, 'candidates' => $cands]);
    }
}
