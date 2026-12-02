BEGIN;

DO $$
BEGIN
    UPDATE storage.buckets
    SET public = false
    WHERE id = 'comment-media';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Storage bucket comment-media was not found';
    END IF;
END;
$$;

DROP POLICY IF EXISTS disable_comment_media_reads
    ON storage.objects;
CREATE POLICY disable_comment_media_reads
    ON storage.objects
    AS RESTRICTIVE
    FOR SELECT
    TO anon, authenticated
    USING (bucket_id <> 'comment-media');

DROP POLICY IF EXISTS disable_comment_media_inserts
    ON storage.objects;
CREATE POLICY disable_comment_media_inserts
    ON storage.objects
    AS RESTRICTIVE
    FOR INSERT
    TO anon, authenticated
    WITH CHECK (bucket_id <> 'comment-media');

DROP POLICY IF EXISTS disable_comment_media_updates
    ON storage.objects;
CREATE POLICY disable_comment_media_updates
    ON storage.objects
    AS RESTRICTIVE
    FOR UPDATE
    TO anon, authenticated
    USING (bucket_id <> 'comment-media')
    WITH CHECK (bucket_id <> 'comment-media');

COMMIT;
