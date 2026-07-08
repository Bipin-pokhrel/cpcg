-- ====================================================================
-- SUPABASE POSTGRESQL SCHEMA & RLS SETUP SCRIPT FOR CPCG DAY CARE
-- ====================================================================

-- 🛠️ COLUMN RECOVERY & REPAIR SCRIPTS
-- If you accidentally deleted some columns of the blogs table, run either:
-- 
-- OPTION A (RECOMMENDED - Safe repair to add missing columns without losing any existing posts):
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS tag TEXT DEFAULT 'Awareness';
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS emoji TEXT DEFAULT '📢';
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS excerpt TEXT;
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS header_bg TEXT DEFAULT 'linear-gradient(135deg, #1d4ed8, #3b82f6)';
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS image_url TEXT;
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS sections JSONB DEFAULT '[]'::jsonb;
--   ALTER TABLE public.blogs ADD COLUMN IF NOT EXISTS bullets JSONB DEFAULT '[]'::jsonb;
--
-- OPTION B (Recreate blogs table completely - WILL DELETE existing blog posts):
--   DROP TABLE IF EXISTS public.blogs CASCADE;

-- 1. CREATE TABLES
DROP TABLE IF EXISTS public.blogs CASCADE;
CREATE TABLE IF NOT EXISTS public.blogs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    tag TEXT DEFAULT 'Awareness',
    emoji TEXT DEFAULT '📢',
    date TEXT NOT NULL,
    excerpt TEXT,
    header_bg TEXT DEFAULT 'linear-gradient(135deg, #1d4ed8, #3b82f6)',
    image_url TEXT,
    sections JSONB DEFAULT '[]'::jsonb,
     created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.gallery (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    image_url TEXT NOT NULL,
    alt_text TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.founders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    bio TEXT NOT NULL,
    display_order INT DEFAULT 0,
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.contacts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT,
    message TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. ENABLE ROW LEVEL SECURITY (RLS)
ALTER TABLE public.blogs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gallery ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.founders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;

-- 3. RLS POLICIES FOR PUBLIC ACCESS
DROP POLICY IF EXISTS "Allow public read access for blogs" ON public.blogs;
CREATE POLICY "Allow public read access for blogs" ON public.blogs FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public read access for gallery" ON public.gallery;
CREATE POLICY "Allow public read access for gallery" ON public.gallery FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public read access for founders" ON public.founders;
CREATE POLICY "Allow public read access for founders" ON public.founders FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public insert for contacts" ON public.contacts;
CREATE POLICY "Allow public insert for contacts" ON public.contacts FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Allow authenticated read for contacts" ON public.contacts;
CREATE POLICY "Allow authenticated read for contacts" ON public.contacts FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Allow authenticated delete for contacts" ON public.contacts;
CREATE POLICY "Allow authenticated delete for contacts" ON public.contacts FOR DELETE TO authenticated USING (true);

-- 4. RLS POLICIES FOR AUTHENTICATED ADMIN ACCESS (CRUD)
-- Note: FOR INSERT requires WITH CHECK (true), NOT USING (true).

-- Blogs policies
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.blogs;
CREATE POLICY "Enable insert for authenticated users only" ON public.blogs FOR INSERT TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "Enable update for authenticated users only" ON public.blogs;
CREATE POLICY "Enable update for authenticated users only" ON public.blogs FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Enable delete for authenticated users only" ON public.blogs;
CREATE POLICY "Enable delete for authenticated users only" ON public.blogs FOR DELETE TO authenticated USING (true);

-- Gallery policies
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.gallery;
CREATE POLICY "Enable insert for authenticated users only" ON public.gallery FOR INSERT TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "Enable update for authenticated users only" ON public.gallery;
CREATE POLICY "Enable update for authenticated users only" ON public.gallery FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Enable delete for authenticated users only" ON public.gallery;
CREATE POLICY "Enable delete for authenticated users only" ON public.gallery FOR DELETE TO authenticated USING (true);

-- Founders policies
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.founders;
CREATE POLICY "Enable insert for authenticated users only" ON public.founders FOR INSERT TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "Enable update for authenticated users only" ON public.founders;
CREATE POLICY "Enable update for authenticated users only" ON public.founders FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Enable delete for authenticated users only" ON public.founders;
CREATE POLICY "Enable delete for authenticated users only" ON public.founders FOR DELETE TO authenticated USING (true);

-- 5. STORAGE BUCKET SETUP ('media')
INSERT INTO storage.buckets (id, name, public) VALUES ('media', 'media', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- Storage RLS policies
DROP POLICY IF EXISTS "Public media access" ON storage.objects;
CREATE POLICY "Public media access" ON storage.objects FOR SELECT USING (bucket_id = 'media');

DROP POLICY IF EXISTS "Authenticated users media insert" ON storage.objects;
CREATE POLICY "Authenticated users media insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'media');

DROP POLICY IF EXISTS "Authenticated users media update" ON storage.objects;
CREATE POLICY "Authenticated users media update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'media') WITH CHECK (bucket_id = 'media');

DROP POLICY IF EXISTS "Authenticated users media delete" ON storage.objects;
CREATE POLICY "Authenticated users media delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'media');
