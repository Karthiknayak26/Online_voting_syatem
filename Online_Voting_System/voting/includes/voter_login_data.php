<?php
// Expects $con (mysqli) and $phone (the submitted number) from the calling page.

require_once __DIR__ . '/config.php';

// Digits only. Validates the input and makes the query below safe.
$phone = preg_replace('/\D/', '', (string) $phone);

$reg_query = "SELECT * FROM register WHERE phone='" . mysqli_real_escape_string($con, $phone) . "'";
$reg_data  = mysqli_query($con, $reg_query);
$result    = mysqli_fetch_assoc($reg_data);

$_SESSION['fname']  = isset($result['fname'])  ? $result['fname']  : null;
$_SESSION['lname']  = isset($result['lname'])  ? $result['lname']  : null;
$_SESSION['idnum']  = isset($result['idnum'])  ? $result['idnum']  : null;
$_SESSION['phone']  = isset($result['phone'])  ? $result['phone']  : null;
$_SESSION['idcard'] = isset($result['idcard']) ? $result['idcard'] : null;
$_SESSION['verify'] = isset($result['verify']) ? $result['verify'] : null;
$_SESSION['status'] = isset($result['status']) ? $result['status'] : null;

// Any earlier code is dead as soon as a new login starts.
unset($_SESSION['otp'], $_SESSION['otp_time'], $_SESSION['otp_attempts'],
      $_SESSION['otp_demo'], $_SESSION['otp_error']);

if ($_SESSION['phone'] === null) {
    echo "<script>alert('This number is not registered.');history.back()</script>";
    exit;
}

if ($_SESSION['verify'] !== 'yes') {
    echo "<script>alert('Your registration is waiting for admin approval.');location.href='index.php'</script>";
    exit;
}

// The one place a code is created.
$otp = random_int(100000, 999999);

$_SESSION['otp']          = (string) $otp;
$_SESSION['otp_time']     = time();
$_SESSION['otp_attempts'] = 0;
$_SESSION['otp_demo']     = 0;

$demo_phone   = env_or('DEMO_PHONE', '9000000001');
$demo_enabled = !in_array(strtolower($demo_phone), ['', 'off', 'none'], true);

if ($demo_enabled && $phone === $demo_phone) {
    // Demo login: the code is shown on the next page instead of being texted.
    $_SESSION['otp_demo'] = 1;
} elseif (!send_otp_sms($phone, $otp)) {
    // No fallback to showing the code. That is the hole being closed.
    unset($_SESSION['otp']);
    echo "<script>alert('We could not send the code to this number.');history.back()</script>";
    exit;
}

// Still locked. voting-system.php is the only place this becomes 1.
$_SESSION['userLogin'] = 0;
$_SESSION['error'] = '';
