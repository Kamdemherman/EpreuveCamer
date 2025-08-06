-- Users table (extends auth.users)
CREATE TABLE public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    full_name TEXT,
    education_level TEXT CHECK (education_level IN ('bepc', 'probatoire', 'bac', 'gce_o_level', 'gce_a_level')),
    specialty TEXT CHECK (specialty IN ('scientifique', 'litteraire', 'technique', 'arts', 'science', 'arts_and_humanities')),
    system_preference TEXT CHECK (system_preference IN ('francophone', 'anglophone')) DEFAULT 'francophone',
    subscription_type TEXT CHECK (subscription_type IN ('free', 'premium', 'unlimited')) DEFAULT 'free',
    subscription_expires_at TIMESTAMP WITH TIME ZONE,
    credits INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Subjects table
CREATE TABLE public.subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    code TEXT UNIQUE NOT NULL,
    system TEXT CHECK (system IN ('francophone', 'anglophone')) NOT NULL,
    education_levels TEXT[] NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Exam papers table
CREATE TABLE public.exam_papers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    education_level TEXT NOT NULL,
    specialty TEXT,
    year INTEGER NOT NULL CHECK (year >= 2010 AND year <= 2024),
    system TEXT CHECK (system IN ('francophone', 'anglophone')) NOT NULL,
    exam_type TEXT CHECK (exam_type IN ('bepc', 'probatoire', 'bac', 'gce_o_level', 'gce_a_level')) NOT NULL,
    session TEXT CHECK (session IN ('normale', 'rattrapage', 'may_june', 'nov_dec')),
    pdf_url TEXT,
    answers_pdf_url TEXT,
    is_premium BOOLEAN DEFAULT FALSE,
    download_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- User favorites table
CREATE TABLE public.user_favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    exam_paper_id UUID REFERENCES exam_papers(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, exam_paper_id)
);

-- User history table
CREATE TABLE public.user_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    exam_paper_id UUID REFERENCES exam_papers(id) ON DELETE CASCADE,
    viewed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, exam_paper_id)
);

-- Payments table
CREATE TABLE public.payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    currency TEXT DEFAULT 'XAF',
    payment_method TEXT CHECK (payment_method IN ('cinetpay', 'stripe')),
    payment_type TEXT CHECK (payment_type IN ('per_answer', 'package_10', 'package_50', 'monthly_subscription')),
    status TEXT CHECK (status IN ('pending', 'completed', 'failed', 'cancelled')) DEFAULT 'pending',
    transaction_id TEXT UNIQUE,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Downloads table (for offline access)
CREATE TABLE public.downloads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    exam_paper_id UUID REFERENCES exam_papers(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    downloaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, exam_paper_id)
);

-- Create indexes for better performance
CREATE INDEX idx_exam_papers_subject ON exam_papers(subject_id);
CREATE INDEX idx_exam_papers_year ON exam_papers(year);
CREATE INDEX idx_exam_papers_system ON exam_papers(system);
CREATE INDEX idx_exam_papers_education_level ON exam_papers(education_level);
CREATE INDEX idx_user_favorites_user ON user_favorites(user_id);
CREATE INDEX idx_user_history_user ON user_history(user_id);
CREATE INDEX idx_payments_user ON payments(user_id);
CREATE INDEX idx_downloads_user ON downloads(user_id);