
START TRANSACTION;

UPDATE show_seats
SET
    status = 'HELD',
    hold_token = 'hold-user-a-001',
    hold_expires_at = DATE_ADD(
        NOW(6), INTERVAL 5 MINUTE
    )
WHERE show_id = 1
  AND seat_id = 1
  AND (
      status = 'AVAILABLE'
      OR (
          status = 'HELD'
          AND hold_expires_at <= NOW(6)
      )
  );

SELECT ROW_COUNT() AS seats_acquired;

COMMIT;
