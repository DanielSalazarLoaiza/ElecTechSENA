<?php
namespace App\Helpers;

use GuzzleHttp\Client;
use App\Config\Env;

final class GeoIP
{
    public static function clientIp(): string
    {
        $keys = ['HTTP_CLIENT_IP', 'HTTP_X_FORWARDED_FOR', 'HTTP_X_REAL_IP', 'REMOTE_ADDR'];
        foreach ($keys as $k) {
            if (!empty($_SERVER[$k])) {
                $ipList = explode(',', (string)$_SERVER[$k]);
                $ip = trim($ipList[0]);
                if ($ip !== '') return $ip;
            }
        }
        return '0.0.0.0';
    }

    public static function lookup(string $ip): string
    {
        // Localhost/private ranges
        if (preg_match('/^(127\.0\.0\.1|::1|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)/', $ip)) {
            return 'Local Network';
        }
        // Try ip-api.com (sin API key)
        try {
            $client = new Client([ 'timeout' => 3.0 ]);
            $res = $client->get("http://ip-api.com/json/{$ip}?fields=status,country,regionName,city");
            $data = json_decode((string) $res->getBody(), true);
            if (isset($data['status']) && $data['status'] === 'success') {
                $country = $data['country'] ?? '';
                $region  = $data['regionName'] ?? '';
                $city    = $data['city'] ?? '';
                return trim("{$country}, {$region}, {$city}", ' ,');
            }
        } catch (\Throwable $e) {
            // ignore
        }
        return 'Unknown';
    }
}
