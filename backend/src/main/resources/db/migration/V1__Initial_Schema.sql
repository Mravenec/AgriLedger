-- Create enum types
CREATE TYPE cow_status AS ENUM ('REGISTERED', 'ACTIVE', 'SOLD', 'DECEASED');
CREATE TYPE investment_status AS ENUM ('PENDING', 'ACTIVE', 'LIQUIDATED', 'CANCELLED');
CREATE TYPE transaction_type AS ENUM ('INVESTMENT', 'DIVIDEND', 'WITHDRAWAL', 'FEE');

-- Users table
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    wallet_address VARCHAR(42) NOT NULL UNIQUE,
    email VARCHAR(255) UNIQUE,
    full_name VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Roles table
CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- User roles junction table
CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- Cattle (Cows) table
CREATE TABLE cattle (
    id BIGSERIAL PRIMARY KEY,
    nft_id VARCHAR(255) UNIQUE,
    name VARCHAR(255) NOT NULL,
    breed VARCHAR(100),
    date_of_birth DATE,
    purchase_date DATE NOT NULL,
    purchase_price DECIMAL(20, 6) NOT NULL,
    status cow_status NOT NULL DEFAULT 'REGISTERED',
    metadata JSONB,
    created_by BIGINT NOT NULL REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Cattle status history
CREATE TABLE cattle_status_history (
    id BIGSERIAL PRIMARY KEY,
    cattle_id BIGINT NOT NULL REFERENCES cattle(id) ON DELETE CASCADE,
    status cow_status NOT NULL,
    notes TEXT,
    changed_by BIGINT NOT NULL REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Investment opportunities
CREATE TABLE investment_opportunities (
    id BIGSERIAL PRIMARY KEY,
    cattle_id BIGINT NOT NULL REFERENCES cattle(id) ON DELETE CASCADE,
    total_shares INTEGER NOT NULL,
    shares_available INTEGER NOT NULL,
    price_per_share DECIMAL(20, 6) NOT NULL,
    start_date TIMESTAMP WITH TIME ZONE NOT NULL,
    end_date TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CHECK (shares_available <= total_shares AND shares_available >= 0)
);

-- Investments
CREATE TABLE investments (
    id BIGSERIAL PRIMARY KEY,
    opportunity_id BIGINT NOT NULL REFERENCES investment_opportunities(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    nft_id VARCHAR(255) UNIQUE,
    shares INTEGER NOT NULL,
    amount_stark DECIMAL(20, 6) NOT NULL,
    status investment_status NOT NULL DEFAULT 'PENDING',
    transaction_hash VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE
);

-- Transactions
CREATE TABLE transactions (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    investment_id BIGINT REFERENCES investments(id) ON DELETE SET NULL,
    cattle_id BIGINT REFERENCES cattle(id) ON DELETE SET NULL,
    type transaction_type NOT NULL,
    amount_stark DECIMAL(20, 6) NOT NULL,
    transaction_hash VARCHAR(255) UNIQUE,
    status VARCHAR(50) NOT NULL,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP WITH TIME ZONE
);

-- System settings
CREATE TABLE system_settings (
    id SERIAL PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_value TEXT,
    description TEXT,
    updated_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX idx_cattle_status ON cattle(status);
CREATE INDEX idx_investments_user_id ON investments(user_id);
CREATE INDEX idx_investments_opportunity_id ON investments(opportunity_id);
CREATE INDEX idx_investments_status ON investments(status);
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
CREATE INDEX idx_transactions_investment_id ON transactions(investment_id);
CREATE INDEX idx_transactions_cattle_id ON transactions(cattle_id);
CREATE INDEX idx_transactions_type ON transactions(type);

-- Insert default roles
INSERT INTO roles (name, description) VALUES 
    ('ADMIN', 'System administrator with full access'),
    ('CARETAKER', 'Responsible for managing cattle'),
    ('INVESTOR', 'Can invest in cattle');

-- Insert initial system settings
INSERT INTO system_settings (setting_key, setting_value, description) VALUES 
    ('PLATFORM_FEE_PERCENTAGE', '5', 'Percentage fee taken by the platform'),
    ('CARETAKER_FEE_PERCENTAGE', '10', 'Percentage fee for the caretaker'),
    ('MIN_INVESTMENT_AMOUNT', '100', 'Minimum investment amount in STRK'),
    ('CONTRACT_VERSION', '1.0.0', 'Current smart contract version');

-- Create function to update updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for automatic updated_at updates
CREATE TRIGGER update_cattle_updated_at
BEFORE UPDATE ON cattle
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_investment_opportunities_updated_at
BEFORE UPDATE ON investment_opportunities
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_investments_updated_at
BEFORE UPDATE ON investments
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to handle share updates
CREATE OR REPLACE FUNCTION update_shares_available()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.status = 'ACTIVE' AND OLD.status != 'ACTIVE') THEN
        UPDATE investment_opportunities 
        SET shares_available = shares_available - NEW.shares
        WHERE id = NEW.opportunity_id;
    ELSIF TG_OP = 'UPDATE' AND NEW.status = 'CANCELLED' AND OLD.status = 'PENDING' THEN
        UPDATE investment_opportunities 
        SET shares_available = shares_available + NEW.shares
        WHERE id = NEW.opportunity_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for share updates
CREATE TRIGGER update_shares_trigger
AFTER INSERT OR UPDATE OF status ON investments
FOR EACH ROW EXECUTE FUNCTION update_shares_available();
