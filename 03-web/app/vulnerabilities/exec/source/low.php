<?php

if( isset( $_POST[ 'Submit' ]  ) ) {
	// Get input
	$target = $_REQUEST[ 'ip' ];

	// Validacion estricta: solo una direccion IP. escapeshellarg neutraliza
	// metacaracteres incluso si la validacion fallara.
	if( filter_var( $target, FILTER_VALIDATE_IP ) === false ) {
		$cmd = "Direccion IP no valida.";
	}
	elseif( stristr( php_uname( 's' ), 'Windows NT' ) ) {
		$cmd = shell_exec( 'ping  ' . escapeshellarg( $target ) );
	}
	else {
		$cmd = shell_exec( 'ping  -c 4 ' . escapeshellarg( $target ) );
	}

	// Feedback for the end user
	$html .= "<pre>{$cmd}</pre>";
}

?>
