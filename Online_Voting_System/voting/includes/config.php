<?php
// Reads a setting from the container environment.
function env_or($name, $default = '')
{
    $value = getenv($name);
    if ($value === false || $value === '') {
        $value = isset($_SERVER[$name]) ? $_SERVER[$name] : '';
    }
    return $value === '' ? $default : $value;
}

// Sends an OTP by SMS through the Fast2SMS OTP API.
// Returns true only when Fast2SMS accepted the request.
function send_otp_sms($phone, $otp)
{
    $key    = env_or('FAST2SMS_KEY');
    $otp_id = env_or('FAST2SMS_OTP_ID');

    if ($key === '' || $otp_id === '') {
        return false;
    }

    $payload = json_encode([
        'mobile'     => $phone,
        'otp_id'     => $otp_id,
        'otp'        => (string) $otp,
        'otp_length' => 6,
        'otp_expiry' => 5,
    ]);

    $ch = curl_init('https://www.fast2sms.com/dev/otp/send');
    curl_setopt_array($ch, [
        CURLOPT_POST           => true,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 15,
        CURLOPT_HTTPHEADER     => [
            'authorization: ' . $key,
            'Content-Type: application/json',
        ],
        CURLOPT_POSTFIELDS     => $payload,
    ]);

    $body      = curl_exec($ch);
    $http      = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($body === false || $curlError !== '') {
        error_log('Fast2SMS curl error: ' . $curlError);
        return false;
    }

    $res = json_decode($body, true);
    if ($http !== 200 || empty($res['return'])) {
        error_log('Fast2SMS send failed: HTTP ' . $http . ' ' . $body);
        return false;
    }

    return true;
}
