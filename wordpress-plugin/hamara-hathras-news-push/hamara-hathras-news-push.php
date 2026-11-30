<?php
/**
 * Plugin Name: Hamara Hathras News Push Notifications
 * Description: Sends a Firebase Cloud Messaging notification when a WordPress post is published.
 * Version: 1.0.0
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

add_action( 'transition_post_status', 'hh_send_news_push_on_publish', 10, 3 );

/** Send one notification for each new post publication (not later edits). */
function hh_send_news_push_on_publish( $new_status, $old_status, $post ) {
	if (
		'publish' !== $new_status ||
		'publish' === $old_status ||
		! $post instanceof WP_Post ||
		'post' !== $post->post_type ||
		wp_is_post_revision( $post->ID ) ||
		wp_is_post_autosave( $post->ID )
	) {
		return;
	}

	$credentials_file = defined( 'HH_FIREBASE_SERVICE_ACCOUNT_FILE' )
		? HH_FIREBASE_SERVICE_ACCOUNT_FILE
		: '';
	if ( ! $credentials_file || ! is_readable( $credentials_file ) ) {
		hh_news_push_log( 'Firebase service account file is missing or unreadable.' );
		return;
	}

	$credentials = json_decode( file_get_contents( $credentials_file ), true );
	if (
		! is_array( $credentials ) ||
		empty( $credentials['project_id'] ) ||
		empty( $credentials['client_email'] ) ||
		empty( $credentials['private_key'] )
	) {
		hh_news_push_log( 'Firebase service account file is invalid.' );
		return;
	}

	$access_token = hh_firebase_access_token( $credentials );
	if ( is_wp_error( $access_token ) ) {
		hh_news_push_log( 'Could not obtain a Firebase access token: ' . $access_token->get_error_message() );
		return;
	}

	$title = wp_strip_all_tags( get_the_title( $post ) );
	$excerpt = has_excerpt( $post )
		? get_the_excerpt( $post )
		: wp_trim_words( wp_strip_all_tags( strip_shortcodes( $post->post_content ) ), 28, '…' );
	$body = wp_strip_all_tags( $excerpt );
	$image = get_the_post_thumbnail_url( $post, 'large' );
	$message = array(
		'topic'        => 'hamara_hathras_news',
		'notification' => array(
			'title' => $title,
			'body'  => $body,
		),
		'data'         => array(
			'post_id'     => (string) $post->ID,
			'title'       => $title,
			'body'        => $body,
			'link'        => get_permalink( $post ),
			'image'       => $image ? $image : '',
			'published_at'=> get_post_time( 'c', true, $post ),
		),
	);

	$response = wp_remote_post(
		'https://fcm.googleapis.com/v1/projects/' . rawurlencode( $credentials['project_id'] ) . '/messages:send',
		array(
			'timeout' => 15,
			'headers' => array(
				'Authorization' => 'Bearer ' . $access_token,
				'Content-Type'  => 'application/json; charset=utf-8',
			),
			'body'    => wp_json_encode( array( 'message' => $message ) ),
		)
	);

	if ( is_wp_error( $response ) ) {
		hh_news_push_log( 'Firebase send request failed: ' . $response->get_error_message() );
		return;
	}

	$status = wp_remote_retrieve_response_code( $response );
	if ( $status < 200 || $status >= 300 ) {
		$response_body = json_decode( wp_remote_retrieve_body( $response ), true );
		$error_message = is_array( $response_body )
			? ( $response_body['error']['message'] ?? 'No error details returned.' )
			: 'No error details returned.';
		hh_news_push_log( 'Firebase rejected a news notification (HTTP ' . absint( $status ) . '): ' . sanitize_text_field( $error_message ) );
	}
}

/** Return a cached OAuth access token for the Firebase service account. */
function hh_firebase_access_token( $credentials ) {
	$cache_key = 'hh_firebase_access_token_' . md5( $credentials['client_email'] );
	$cached    = get_transient( $cache_key );
	if ( is_string( $cached ) && '' !== $cached ) {
		return $cached;
	}

	$now       = time();
	$claims    = array(
		'iss'   => $credentials['client_email'],
		'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
		'aud'   => 'https://oauth2.googleapis.com/token',
		'iat'   => $now,
		'exp'   => $now + 3600,
	);
	$unsigned  = hh_jwt_base64url( wp_json_encode( array( 'alg' => 'RS256', 'typ' => 'JWT' ) ) ) . '.' . hh_jwt_base64url( wp_json_encode( $claims ) );
	$signature = '';
	$key       = openssl_pkey_get_private( $credentials['private_key'] );
	if ( ! $key || ! openssl_sign( $unsigned, $signature, $key, OPENSSL_ALGO_SHA256 ) ) {
		return new WP_Error( 'hh_firebase_jwt_error', 'Could not sign the Firebase service account token.' );
	}
	$jwt = $unsigned . '.' . hh_jwt_base64url( $signature );

	$response = wp_remote_post(
		'https://oauth2.googleapis.com/token',
		array(
			'timeout' => 15,
			'headers' => array( 'Content-Type' => 'application/x-www-form-urlencoded' ),
			'body'    => array(
				'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
				'assertion'  => $jwt,
			),
		)
	);
	if ( is_wp_error( $response ) ) {
		return $response;
	}

	$body = json_decode( wp_remote_retrieve_body( $response ), true );
	if ( wp_remote_retrieve_response_code( $response ) < 200 || wp_remote_retrieve_response_code( $response ) >= 300 || empty( $body['access_token'] ) ) {
		return new WP_Error( 'hh_firebase_token_error', 'Google OAuth did not return an access token.' );
	}

	$expires = isset( $body['expires_in'] ) ? max( 60, absint( $body['expires_in'] ) - 60 ) : 3300;
	set_transient( $cache_key, $body['access_token'], $expires );
	return $body['access_token'];
}

function hh_jwt_base64url( $value ) {
	return rtrim( strtr( base64_encode( $value ), '+/', '-_' ), '=' );
}

function hh_news_push_log( $message ) {
	if ( defined( 'WP_DEBUG' ) && WP_DEBUG ) {
		error_log( '[Hamara Hathras News Push] ' . $message );
	}
}
