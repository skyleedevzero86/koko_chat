-- One-time migration: align legacy camelCase columns with CamelCaseToUnderscoresNamingStrategy.
--
-- Why not rely on ddl-auto=update?
-- If the DB has createdAt but JPA expects created_at, Hibernate may try:
--   ALTER TABLE users ADD COLUMN created_at datetime(6) NOT NULL
-- Existing rows get MySQL's zero-date default (0000-00-00), which MySQL 8 rejects.
-- Renaming (CHANGE COLUMN) preserves real values and avoids that failure.
--
-- Safe to run when both camelCase and snake_case duplicates exist (dev finsight DB).

USE finsight;

-- users
UPDATE users SET display_name = COALESCE(display_name, displayName);
UPDATE users SET last_login_at = COALESCE(last_login_at, lastLoginAt);
UPDATE users SET login_fail_count = loginFailCount;
UPDATE users SET password_change_fail_count = passwordChangeFailCount;

ALTER TABLE users
    CHANGE COLUMN createdAt created_at datetime(6) NOT NULL,
    CHANGE COLUMN passwordChangedAt password_changed_at datetime(6) NOT NULL,
    DROP COLUMN displayName,
    DROP COLUMN lastLoginAt,
    DROP COLUMN loginFailCount,
    DROP COLUMN passwordChangeFailCount;

-- chat_rooms
UPDATE chat_rooms SET image_url = COALESCE(image_url, imageUrl);
UPDATE chat_rooms SET is_active = isActive;
UPDATE chat_rooms SET is_private = isPrivate;
UPDATE chat_rooms SET max_members = maxMembers;
UPDATE chat_rooms SET media_mode = mediaMode;
UPDATE chat_rooms SET password_hash = COALESCE(password_hash, passwordHash);

ALTER TABLE chat_rooms
    DROP COLUMN createdAt,
    DROP COLUMN updatedAt,
    DROP COLUMN imageUrl,
    DROP COLUMN isActive,
    DROP COLUMN isPrivate,
    DROP COLUMN maxMembers,
    DROP COLUMN mediaMode,
    DROP COLUMN passwordHash;

-- messages
ALTER TABLE messages
    DROP COLUMN createdAt,
    DROP COLUMN editedAt,
    DROP COLUMN isDeleted,
    DROP COLUMN isEdited,
    DROP COLUMN sequenceNumber;

-- chat_room_members
UPDATE chat_room_members SET is_active = isActive;
UPDATE chat_room_members SET joined_at = joinedAt;
UPDATE chat_room_members SET last_read_message_id = COALESCE(last_read_message_id, lastReadMessageId);
UPDATE chat_room_members SET left_at = COALESCE(left_at, leftAt);

ALTER TABLE chat_room_members
    DROP COLUMN createdAt,
    DROP COLUMN isActive,
    DROP COLUMN joinedAt,
    DROP COLUMN lastReadMessageId,
    DROP COLUMN leftAt;

-- message_attachments
UPDATE message_attachments SET milvus_indexed = milvusIndexed;

ALTER TABLE message_attachments
    DROP COLUMN createdAt,
    DROP COLUMN milvusIndexed;

-- chat_room_invitations
UPDATE chat_room_invitations SET responded_at = COALESCE(responded_at, respondedAt);

ALTER TABLE chat_room_invitations
    DROP COLUMN createdAt,
    DROP COLUMN respondedAt;

-- chat_room_bans
UPDATE chat_room_bans SET is_active = isActive;

ALTER TABLE chat_room_bans
    DROP COLUMN createdAt,
    DROP COLUMN isActive;

-- user_friends
UPDATE user_friends SET is_active = isActive;
UPDATE user_friends SET updated_at = updatedAt;

ALTER TABLE user_friends
    DROP COLUMN createdAt,
    DROP COLUMN isActive,
    DROP COLUMN updatedAt;

-- user_friend_requests
UPDATE user_friend_requests SET responded_at = COALESCE(responded_at, respondedAt);

ALTER TABLE user_friend_requests
    DROP COLUMN createdAt,
    DROP COLUMN respondedAt;

-- user_blocks
UPDATE user_blocks SET is_active = isActive;

ALTER TABLE user_blocks
    DROP COLUMN isActive;
