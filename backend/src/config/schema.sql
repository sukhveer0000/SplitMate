CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash TEXT NOT NULL,

    profile_image TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT users_username_unique UNIQUE (username),
    CONSTRAINT users_email_unique UNIQUE (email)
);


CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    currency_code CHAR(3) NOT NULL DEFAULT 'INR',
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT groups_name_not_empty
        CHECK (LENGTH(TRIM(name)) > 0)
);


CREATE TABLE group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    user_id UUID REFERENCES users(id) ON DELETE SET NULL,

    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,

    role VARCHAR(20) NOT NULL DEFAULT 'member',

    status VARCHAR(20) NOT NULL DEFAULT 'active',

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT group_members_role_check
        CHECK (role IN ('owner', 'admin', 'member')),

    CONSTRAINT group_members_status_check
        CHECK (status IN ('active', 'invited', 'removed')),

    CONSTRAINT group_members_group_id_id_unique
        UNIQUE (group_id, id)
);

CREATE UNIQUE INDEX idx_group_members_email_unique
ON group_members (group_id, LOWER(email));

CREATE UNIQUE INDEX idx_group_members_user_unique
ON group_members (group_id, user_id)
WHERE user_id IS NOT NULL;

CREATE TABLE group_invitations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    invited_by UUID NOT NULL REFERENCES users(id),

    email VARCHAR(255) NOT NULL,

    token_hash TEXT NOT NULL UNIQUE,

    expires_at TIMESTAMPTZ NOT NULL,

    accepted_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE expenses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    title VARCHAR(150) NOT NULL,

    amount_in_paise BIGINT NOT NULL,

    paid_by_member_id UUID NOT NULL,

    split_type VARCHAR(20) NOT NULL DEFAULT 'equal',

    created_by UUID NOT NULL REFERENCES users(id),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    deleted_at TIMESTAMPTZ,

    CONSTRAINT expenses_amount_positive
        CHECK (amount_in_paise > 0),

    CONSTRAINT expenses_split_type_check
        CHECK (split_type IN ('equal', 'exact', 'percentage')),

    CONSTRAINT expenses_group_id_id_unique
        UNIQUE (group_id, id),

    CONSTRAINT expenses_paid_by_member_fk
        FOREIGN KEY (group_id, paid_by_member_id)
        REFERENCES group_members(group_id, id)
);

CREATE TABLE expense_splits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL,

    expense_id UUID NOT NULL,

    member_id UUID NOT NULL,

    amount_in_paise BIGINT NOT NULL,

    percentage_basis_points INTEGER,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT expense_splits_amount_non_negative
        CHECK (amount_in_paise >= 0),

    CONSTRAINT expense_splits_percentage_check
        CHECK (
            percentage_basis_points IS NULL
            OR percentage_basis_points BETWEEN 0 AND 10000
        ),

    CONSTRAINT expense_splits_expense_member_unique
        UNIQUE (expense_id, member_id),

    CONSTRAINT expense_splits_expense_fk
        FOREIGN KEY (group_id, expense_id)
        REFERENCES expenses(group_id, id)
        ON DELETE CASCADE,

    CONSTRAINT expense_splits_member_fk
        FOREIGN KEY (group_id, member_id)
        REFERENCES group_members(group_id, id)
);

CREATE TABLE settlements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    from_member_id UUID NOT NULL,
    to_member_id UUID NOT NULL,

    amount_in_paise BIGINT NOT NULL,

    recorded_by UUID NOT NULL REFERENCES users(id),

    settled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT settlements_amount_positive
        CHECK (amount_in_paise > 0),

    CONSTRAINT settlements_different_members
        CHECK (from_member_id <> to_member_id),

    CONSTRAINT settlements_from_member_fk
        FOREIGN KEY (group_id, from_member_id)
        REFERENCES group_members(group_id, id),

    CONSTRAINT settlements_to_member_fk
        FOREIGN KEY (group_id, to_member_id)
        REFERENCES group_members(group_id, id)
);


CREATE TABLE activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,

    type VARCHAR(50) NOT NULL,

    title VARCHAR(150) NOT NULL,

    description TEXT,

    reference_id UUID,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    group_id UUID REFERENCES groups(id) ON DELETE SET NULL,

    title VARCHAR(150) NOT NULL,

    message TEXT NOT NULL,

    type VARCHAR(50) NOT NULL,

    is_read BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_groups_created_by
ON groups(created_by);

CREATE INDEX idx_group_members_group_id
ON group_members(group_id);

CREATE INDEX idx_group_members_user_id
ON group_members(user_id);

CREATE INDEX idx_expenses_group_id_created_at
ON expenses(group_id, created_at DESC);

CREATE INDEX idx_expense_splits_expense_id
ON expense_splits(expense_id);

CREATE INDEX idx_settlements_group_id
ON settlements(group_id);

CREATE INDEX idx_activity_logs_group_id_created_at
ON activity_logs(group_id, created_at DESC);

CREATE INDEX idx_notifications_user_id_created_at
ON notifications(user_id, created_at DESC);

CREATE INDEX idx_notifications_unread
ON notifications(user_id)
WHERE is_read = FALSE;