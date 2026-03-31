UPDATE document_cases SET dc_content = jsonb_set(dc_content, '{master}', '"4"') WHERE step = 'mount_response' AND jsonb_extract_path_text(dc_content, 'master') = 'Миндияров';
UPDATE document_cases SET dc_content = jsonb_set(dc_content, '{master}', '"4"') WHERE step = 'mount_response' AND jsonb_extract_path_text(dc_content, 'master') = 'Миндияров Н.А';
UPDATE document_cases SET dc_content = jsonb_set(dc_content, '{master}', '"4"') WHERE step = 'mount_response' AND jsonb_extract_path_text(dc_content, 'master') = 'Миндияров Н.А.';
UPDATE document_cases SET dc_content = jsonb_set(dc_content, '{master}', '"4"') WHERE step = 'mount_response' AND jsonb_extract_path_text(dc_content, 'master') = 'Миндияров Н,А';
