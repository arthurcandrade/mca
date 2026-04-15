SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: fn_audit_record_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_audit_record_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
      DECLARE
        excluded_fields text[] := ARRAY[
          'encrypted_password', 'reset_password_token', 'remember_created_at',
          'sign_in_count', 'current_sign_in_at', 'last_sign_in_at',
          'current_sign_in_ip', 'last_sign_in_ip', 'updated_at', 'created_at',
          'reset_password_sent_at', 'uid', 'provider'
        ];
        k text;
        obj_before jsonb;
        obj_after jsonb;
      BEGIN
        IF TG_OP = 'INSERT' THEN
          obj_after := to_jsonb(NEW.*) - excluded_fields;
          obj_before := NULL;
        ELSIF TG_OP = 'UPDATE' THEN
          obj_after := to_jsonb(NEW.*) - excluded_fields;
          obj_before := to_jsonb(OLD.*) - excluded_fields;
        ELSIF TG_OP = 'DELETE' THEN
          obj_after := NULL;
          obj_before := to_jsonb(OLD.*) - excluded_fields;
        END IF;

        IF obj_after IS NOT NULL THEN
          -- Remove secrets
          FOR k IN SELECT jsonb_object_keys(obj_after) LOOP
            IF k LIKE '%secret%' OR k LIKE '%key%' THEN
              obj_after := obj_after - k;
            END IF;
          END LOOP;
        END IF;

        IF obj_before IS NOT NULL THEN
          -- Remove secrets
          FOR k IN SELECT jsonb_object_keys(obj_before) LOOP
            IF k LIKE '%secret%' OR k LIKE '%key%' THEN
              obj_before := obj_before - k;
            END IF;
          END LOOP;
        END IF;

        -- Only insert if there is a difference or it's not an UPDATE
        IF TG_OP != 'UPDATE' OR obj_before IS DISTINCT FROM obj_after THEN
          INSERT INTO audit_logs (item_type, item_id, event, object_before, object_after, metadata, created_at)
          VALUES (
            TG_TABLE_NAME,
            COALESCE(NEW.id, OLD.id),
            TG_OP,
            obj_before,
            obj_after,
            jsonb_build_object(
              'user_id', current_setting('app.current_user_id', true),
              'request_id', current_setting('app.request_id', true)
            ),
            CURRENT_TIMESTAMP
          );
        END IF;

        IF TG_OP = 'DELETE' THEN
          RETURN OLD;
        ELSE
          RETURN NEW;
        END IF;
      END;
      $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assignments (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    role_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assignments_id_seq OWNED BY public.assignments.id;


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    item_type character varying NOT NULL,
    item_id bigint NOT NULL,
    event character varying NOT NULL,
    object_before jsonb,
    object_after jsonb,
    metadata jsonb DEFAULT '{}'::jsonb,
    created_at timestamp(6) without time zone NOT NULL
)
PARTITION BY RANGE (created_at);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: audit_logs_2026; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs_2026 (
    id bigint DEFAULT nextval('public.audit_logs_id_seq'::regclass) NOT NULL,
    item_type character varying NOT NULL,
    item_id bigint NOT NULL,
    event character varying NOT NULL,
    object_before jsonb,
    object_after jsonb,
    metadata jsonb DEFAULT '{}'::jsonb,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: audit_logs_2027; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs_2027 (
    id bigint DEFAULT nextval('public.audit_logs_id_seq'::regclass) NOT NULL,
    item_type character varying NOT NULL,
    item_id bigint NOT NULL,
    event character varying NOT NULL,
    object_before jsonb,
    object_after jsonb,
    metadata jsonb DEFAULT '{}'::jsonb,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: commitment_notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.commitment_notes (
    id bigint NOT NULL,
    source_number character varying,
    action_identifier character varying,
    document_number character varying,
    reference character varying,
    compressed_allocation character varying,
    commited_value_cents bigint DEFAULT 0 NOT NULL,
    commited_value_currency character varying DEFAULT 'BRL'::character varying NOT NULL,
    expense_nature character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    process character varying,
    nature_description character varying,
    financial_resource_type_id bigint,
    contract_id bigint
);


--
-- Name: commitment_notes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.commitment_notes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: commitment_notes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.commitment_notes_id_seq OWNED BY public.commitment_notes.id;


--
-- Name: contract_management_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contract_management_roles (
    id bigint NOT NULL,
    name character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: contract_management_roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.contract_management_roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: contract_management_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.contract_management_roles_id_seq OWNED BY public.contract_management_roles.id;


--
-- Name: contract_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contract_plans (
    id bigint NOT NULL,
    pca_code character varying,
    pca_year character varying,
    object_name character varying,
    process character varying,
    department_id bigint,
    description character varying,
    justification character varying,
    estimated_value_cents bigint DEFAULT 0 NOT NULL,
    estimated_value_currency character varying DEFAULT 'BRL'::character varying NOT NULL,
    priority_level integer DEFAULT 0,
    estimated_date date,
    pendency_description character varying,
    local_description character varying,
    contract_type_id bigint,
    registration_date date,
    status integer DEFAULT 0,
    contract_model integer DEFAULT 0,
    step integer DEFAULT 0,
    financial_resource_type_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    loa_reference character varying(64),
    dod_step integer,
    dod_step_range integer,
    etp_step integer,
    etp_step_range integer,
    ar_step integer,
    ar_step_range integer,
    tr_step integer,
    tr_step_range integer,
    am_step integer,
    am_step_range integer,
    step_updated_at timestamp(6) without time zone
);


--
-- Name: contract_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.contract_plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: contract_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.contract_plans_id_seq OWNED BY public.contract_plans.id;


--
-- Name: contract_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contract_types (
    id bigint NOT NULL,
    name character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: contract_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.contract_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: contract_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.contract_types_id_seq OWNED BY public.contract_types.id;


--
-- Name: contracts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contracts (
    id bigint NOT NULL,
    start_date date,
    end_date date,
    object_name character varying,
    total_value_cents bigint DEFAULT 0 NOT NULL,
    total_value_currency character varying DEFAULT 'BRL'::character varying NOT NULL,
    process character varying,
    notice_number character varying,
    limit_date date,
    monthly_value_cents bigint DEFAULT 0 NOT NULL,
    monthly_value_currency character varying DEFAULT 'BRL'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    supplier_id bigint NOT NULL,
    description text,
    contract_plan_id bigint,
    additive_term_type integer,
    contract_type integer DEFAULT 1
);


--
-- Name: contracts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.contracts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: contracts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.contracts_id_seq OWNED BY public.contracts.id;


--
-- Name: departments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.departments (
    id bigint NOT NULL,
    name character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: departments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.departments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: departments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.departments_id_seq OWNED BY public.departments.id;


--
-- Name: external_services; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.external_services (
    id bigint NOT NULL,
    name character varying NOT NULL,
    slug character varying,
    url character varying NOT NULL,
    category integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: external_services_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.external_services_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: external_services_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.external_services_id_seq OWNED BY public.external_services.id;


--
-- Name: financial_resource_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.financial_resource_types (
    id bigint NOT NULL,
    name character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: financial_resource_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.financial_resource_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: financial_resource_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.financial_resource_types_id_seq OWNED BY public.financial_resource_types.id;


--
-- Name: invoice_commitment_notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoice_commitment_notes (
    id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    commitment_note_id bigint NOT NULL,
    used_value_cents bigint DEFAULT 0 NOT NULL,
    used_value_currency character varying DEFAULT 'BRL'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: invoice_commitment_notes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoice_commitment_notes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: invoice_commitment_notes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoice_commitment_notes_id_seq OWNED BY public.invoice_commitment_notes.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id bigint NOT NULL,
    payment_id bigint NOT NULL,
    identification character varying,
    start_date date,
    end_date date,
    reference_month integer,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: job_titles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_titles (
    id bigint NOT NULL,
    name character varying,
    active boolean DEFAULT true,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: job_titles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.job_titles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: job_titles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.job_titles_id_seq OWNED BY public.job_titles.id;


--
-- Name: management_team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.management_team_members (
    id bigint NOT NULL,
    contract_id bigint NOT NULL,
    team_member_id bigint NOT NULL,
    contract_management_role_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: management_team_members_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.management_team_members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: management_team_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.management_team_members_id_seq OWNED BY public.management_team_members.id;


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id bigint NOT NULL,
    contract_id bigint NOT NULL,
    description character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- Name: planning_team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planning_team_members (
    id bigint NOT NULL,
    contract_plan_id bigint NOT NULL,
    team_member_id bigint NOT NULL,
    plan_role integer,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: planning_team_members_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.planning_team_members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: planning_team_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.planning_team_members_id_seq OWNED BY public.planning_team_members.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying NOT NULL,
    slug character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: supplier_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier_addresses (
    id bigint NOT NULL,
    supplier_id bigint NOT NULL,
    postal_code character varying,
    street_address character varying,
    district character varying,
    city character varying,
    state character varying,
    complement character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: supplier_addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.supplier_addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: supplier_addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.supplier_addresses_id_seq OWNED BY public.supplier_addresses.id;


--
-- Name: supplier_contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier_contacts (
    id bigint NOT NULL,
    supplier_id bigint NOT NULL,
    name character varying,
    "position" character varying,
    phone_number character varying,
    email_address character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: supplier_contacts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.supplier_contacts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: supplier_contacts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.supplier_contacts_id_seq OWNED BY public.supplier_contacts.id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id bigint NOT NULL,
    name character varying,
    trade character varying,
    document_identifier character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: suppliers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suppliers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suppliers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suppliers_id_seq OWNED BY public.suppliers.id;


--
-- Name: team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_members (
    id bigint NOT NULL,
    name character varying,
    registration character varying,
    email character varying,
    active boolean DEFAULT true NOT NULL,
    job_title_id bigint NOT NULL,
    department_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: team_members_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.team_members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: team_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.team_members_id_seq OWNED BY public.team_members.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    email character varying DEFAULT ''::character varying NOT NULL,
    encrypted_password character varying DEFAULT ''::character varying NOT NULL,
    reset_password_token character varying,
    reset_password_sent_at timestamp(6) without time zone,
    remember_created_at timestamp(6) without time zone,
    name character varying NOT NULL,
    registration character varying NOT NULL,
    uid character varying,
    provider character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    active boolean DEFAULT true
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: audit_logs_2026; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ATTACH PARTITION public.audit_logs_2026 FOR VALUES FROM ('2026-01-01 00:00:00') TO ('2027-01-01 00:00:00');


--
-- Name: audit_logs_2027; Type: TABLE ATTACH; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ATTACH PARTITION public.audit_logs_2027 FOR VALUES FROM ('2027-01-01 00:00:00') TO ('2028-01-01 00:00:00');


--
-- Name: assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments ALTER COLUMN id SET DEFAULT nextval('public.assignments_id_seq'::regclass);


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Name: commitment_notes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commitment_notes ALTER COLUMN id SET DEFAULT nextval('public.commitment_notes_id_seq'::regclass);


--
-- Name: contract_management_roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_management_roles ALTER COLUMN id SET DEFAULT nextval('public.contract_management_roles_id_seq'::regclass);


--
-- Name: contract_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_plans ALTER COLUMN id SET DEFAULT nextval('public.contract_plans_id_seq'::regclass);


--
-- Name: contract_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_types ALTER COLUMN id SET DEFAULT nextval('public.contract_types_id_seq'::regclass);


--
-- Name: contracts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts ALTER COLUMN id SET DEFAULT nextval('public.contracts_id_seq'::regclass);


--
-- Name: departments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments ALTER COLUMN id SET DEFAULT nextval('public.departments_id_seq'::regclass);


--
-- Name: external_services id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_services ALTER COLUMN id SET DEFAULT nextval('public.external_services_id_seq'::regclass);


--
-- Name: financial_resource_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.financial_resource_types ALTER COLUMN id SET DEFAULT nextval('public.financial_resource_types_id_seq'::regclass);


--
-- Name: invoice_commitment_notes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_commitment_notes ALTER COLUMN id SET DEFAULT nextval('public.invoice_commitment_notes_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: job_titles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_titles ALTER COLUMN id SET DEFAULT nextval('public.job_titles_id_seq'::regclass);


--
-- Name: management_team_members id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.management_team_members ALTER COLUMN id SET DEFAULT nextval('public.management_team_members_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: planning_team_members id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planning_team_members ALTER COLUMN id SET DEFAULT nextval('public.planning_team_members_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: supplier_addresses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_addresses ALTER COLUMN id SET DEFAULT nextval('public.supplier_addresses_id_seq'::regclass);


--
-- Name: supplier_contacts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_contacts ALTER COLUMN id SET DEFAULT nextval('public.supplier_contacts_id_seq'::regclass);


--
-- Name: suppliers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN id SET DEFAULT nextval('public.suppliers_id_seq'::regclass);


--
-- Name: team_members id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members ALTER COLUMN id SET DEFAULT nextval('public.team_members_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: assignments assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id, created_at);


--
-- Name: audit_logs_2026 audit_logs_2026_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs_2026
    ADD CONSTRAINT audit_logs_2026_pkey PRIMARY KEY (id, created_at);


--
-- Name: audit_logs_2027 audit_logs_2027_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs_2027
    ADD CONSTRAINT audit_logs_2027_pkey PRIMARY KEY (id, created_at);


--
-- Name: commitment_notes commitment_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commitment_notes
    ADD CONSTRAINT commitment_notes_pkey PRIMARY KEY (id);


--
-- Name: contract_management_roles contract_management_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_management_roles
    ADD CONSTRAINT contract_management_roles_pkey PRIMARY KEY (id);


--
-- Name: contract_plans contract_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_plans
    ADD CONSTRAINT contract_plans_pkey PRIMARY KEY (id);


--
-- Name: contract_types contract_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_types
    ADD CONSTRAINT contract_types_pkey PRIMARY KEY (id);


--
-- Name: contracts contracts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT contracts_pkey PRIMARY KEY (id);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- Name: external_services external_services_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_services
    ADD CONSTRAINT external_services_pkey PRIMARY KEY (id);


--
-- Name: financial_resource_types financial_resource_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.financial_resource_types
    ADD CONSTRAINT financial_resource_types_pkey PRIMARY KEY (id);


--
-- Name: invoice_commitment_notes invoice_commitment_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_commitment_notes
    ADD CONSTRAINT invoice_commitment_notes_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: job_titles job_titles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_titles
    ADD CONSTRAINT job_titles_pkey PRIMARY KEY (id);


--
-- Name: management_team_members management_team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.management_team_members
    ADD CONSTRAINT management_team_members_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: planning_team_members planning_team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planning_team_members
    ADD CONSTRAINT planning_team_members_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: supplier_addresses supplier_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_addresses
    ADD CONSTRAINT supplier_addresses_pkey PRIMARY KEY (id);


--
-- Name: supplier_contacts supplier_contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_contacts
    ADD CONSTRAINT supplier_contacts_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: team_members team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: index_audit_logs_on_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_audit_logs_on_created_at ON ONLY public.audit_logs USING btree (created_at DESC);


--
-- Name: audit_logs_2026_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2026_created_at_idx ON public.audit_logs_2026 USING btree (created_at DESC);


--
-- Name: index_audit_logs_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_audit_logs_on_user_id ON ONLY public.audit_logs USING btree (((metadata ->> 'user_id'::text)));


--
-- Name: audit_logs_2026_expr_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2026_expr_idx ON public.audit_logs_2026 USING btree (((metadata ->> 'user_id'::text)));


--
-- Name: index_audit_logs_on_item; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_audit_logs_on_item ON ONLY public.audit_logs USING btree (item_type, item_id);


--
-- Name: audit_logs_2026_item_type_item_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2026_item_type_item_id_idx ON public.audit_logs_2026 USING btree (item_type, item_id);


--
-- Name: audit_logs_2027_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2027_created_at_idx ON public.audit_logs_2027 USING btree (created_at DESC);


--
-- Name: audit_logs_2027_expr_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2027_expr_idx ON public.audit_logs_2027 USING btree (((metadata ->> 'user_id'::text)));


--
-- Name: audit_logs_2027_item_type_item_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_2027_item_type_item_id_idx ON public.audit_logs_2027 USING btree (item_type, item_id);


--
-- Name: index_assignments_on_role_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignments_on_role_id ON public.assignments USING btree (role_id);


--
-- Name: index_assignments_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignments_on_user_id ON public.assignments USING btree (user_id);


--
-- Name: index_assignments_on_user_id_and_role_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_assignments_on_user_id_and_role_id ON public.assignments USING btree (user_id, role_id);


--
-- Name: index_commitment_notes_on_contract_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_commitment_notes_on_contract_id ON public.commitment_notes USING btree (contract_id);


--
-- Name: index_commitment_notes_on_document_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_commitment_notes_on_document_number ON public.commitment_notes USING btree (document_number);


--
-- Name: index_commitment_notes_on_financial_resource_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_commitment_notes_on_financial_resource_type_id ON public.commitment_notes USING btree (financial_resource_type_id);


--
-- Name: index_contract_plans_on_contract_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_contract_plans_on_contract_type_id ON public.contract_plans USING btree (contract_type_id);


--
-- Name: index_contract_plans_on_department_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_contract_plans_on_department_id ON public.contract_plans USING btree (department_id);


--
-- Name: index_contract_plans_on_financial_resource_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_contract_plans_on_financial_resource_type_id ON public.contract_plans USING btree (financial_resource_type_id);


--
-- Name: index_contracts_on_contract_plan_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_contracts_on_contract_plan_id ON public.contracts USING btree (contract_plan_id);


--
-- Name: index_contracts_on_supplier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_contracts_on_supplier_id ON public.contracts USING btree (supplier_id);


--
-- Name: index_external_services_on_active_and_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_external_services_on_active_and_category ON public.external_services USING btree (active, category);


--
-- Name: index_external_services_on_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_external_services_on_name ON public.external_services USING btree (name);


--
-- Name: index_external_services_on_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_external_services_on_slug ON public.external_services USING btree (slug);


--
-- Name: index_invoice_comm_notes_on_invoice_and_note; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_invoice_comm_notes_on_invoice_and_note ON public.invoice_commitment_notes USING btree (invoice_id, commitment_note_id);


--
-- Name: index_invoice_commitment_notes_on_commitment_note_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_invoice_commitment_notes_on_commitment_note_id ON public.invoice_commitment_notes USING btree (commitment_note_id);


--
-- Name: index_invoice_commitment_notes_on_invoice_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_invoice_commitment_notes_on_invoice_id ON public.invoice_commitment_notes USING btree (invoice_id);


--
-- Name: index_invoices_on_identification; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_invoices_on_identification ON public.invoices USING btree (identification);


--
-- Name: index_invoices_on_payment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_invoices_on_payment_id ON public.invoices USING btree (payment_id);


--
-- Name: index_invoices_on_payment_id_and_identification; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_invoices_on_payment_id_and_identification ON public.invoices USING btree (payment_id, identification);


--
-- Name: index_management_team_members_on_contract_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_management_team_members_on_contract_id ON public.management_team_members USING btree (contract_id);


--
-- Name: index_management_team_members_on_contract_management_role_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_management_team_members_on_contract_management_role_id ON public.management_team_members USING btree (contract_management_role_id);


--
-- Name: index_management_team_members_on_team_member_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_management_team_members_on_team_member_id ON public.management_team_members USING btree (team_member_id);


--
-- Name: index_payments_on_contract_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_payments_on_contract_id ON public.payments USING btree (contract_id);


--
-- Name: index_planning_team_members_on_contract_plan_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_planning_team_members_on_contract_plan_id ON public.planning_team_members USING btree (contract_plan_id);


--
-- Name: index_planning_team_members_on_plan_and_member; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_planning_team_members_on_plan_and_member ON public.planning_team_members USING btree (contract_plan_id, team_member_id);


--
-- Name: index_planning_team_members_on_team_member_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_planning_team_members_on_team_member_id ON public.planning_team_members USING btree (team_member_id);


--
-- Name: index_roles_on_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_roles_on_slug ON public.roles USING btree (slug);


--
-- Name: index_supplier_addresses_on_supplier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_supplier_addresses_on_supplier_id ON public.supplier_addresses USING btree (supplier_id);


--
-- Name: index_supplier_contacts_on_email_address; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_supplier_contacts_on_email_address ON public.supplier_contacts USING btree (email_address);


--
-- Name: index_supplier_contacts_on_supplier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_supplier_contacts_on_supplier_id ON public.supplier_contacts USING btree (supplier_id);


--
-- Name: index_suppliers_on_document_identifier; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_suppliers_on_document_identifier ON public.suppliers USING btree (document_identifier);


--
-- Name: index_team_members_on_department_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_team_members_on_department_id ON public.team_members USING btree (department_id);


--
-- Name: index_team_members_on_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_team_members_on_email ON public.team_members USING btree (email);


--
-- Name: index_team_members_on_job_title_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_team_members_on_job_title_id ON public.team_members USING btree (job_title_id);


--
-- Name: index_team_members_on_registration; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_team_members_on_registration ON public.team_members USING btree (registration);


--
-- Name: index_users_on_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_email ON public.users USING btree (email);


--
-- Name: index_users_on_registration; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_registration ON public.users USING btree (registration);


--
-- Name: index_users_on_reset_password_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_reset_password_token ON public.users USING btree (reset_password_token);


--
-- Name: audit_logs_2026_created_at_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_created_at ATTACH PARTITION public.audit_logs_2026_created_at_idx;


--
-- Name: audit_logs_2026_expr_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_user_id ATTACH PARTITION public.audit_logs_2026_expr_idx;


--
-- Name: audit_logs_2026_item_type_item_id_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_item ATTACH PARTITION public.audit_logs_2026_item_type_item_id_idx;


--
-- Name: audit_logs_2026_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.audit_logs_pkey ATTACH PARTITION public.audit_logs_2026_pkey;


--
-- Name: audit_logs_2027_created_at_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_created_at ATTACH PARTITION public.audit_logs_2027_created_at_idx;


--
-- Name: audit_logs_2027_expr_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_user_id ATTACH PARTITION public.audit_logs_2027_expr_idx;


--
-- Name: audit_logs_2027_item_type_item_id_idx; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.index_audit_logs_on_item ATTACH PARTITION public.audit_logs_2027_item_type_item_id_idx;


--
-- Name: audit_logs_2027_pkey; Type: INDEX ATTACH; Schema: public; Owner: -
--

ALTER INDEX public.audit_logs_pkey ATTACH PARTITION public.audit_logs_2027_pkey;


--
-- Name: assignments audit_trigger_assignments; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_assignments AFTER INSERT OR DELETE OR UPDATE ON public.assignments FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: commitment_notes audit_trigger_commitment_notes; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_commitment_notes AFTER INSERT OR DELETE OR UPDATE ON public.commitment_notes FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: contract_management_roles audit_trigger_contract_management_roles; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_contract_management_roles AFTER INSERT OR DELETE OR UPDATE ON public.contract_management_roles FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: contract_plans audit_trigger_contract_plans; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_contract_plans AFTER INSERT OR DELETE OR UPDATE ON public.contract_plans FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: contract_types audit_trigger_contract_types; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_contract_types AFTER INSERT OR DELETE OR UPDATE ON public.contract_types FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: contracts audit_trigger_contracts; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_contracts AFTER INSERT OR DELETE OR UPDATE ON public.contracts FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: departments audit_trigger_departments; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_departments AFTER INSERT OR DELETE OR UPDATE ON public.departments FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: external_services audit_trigger_external_services; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_external_services AFTER INSERT OR DELETE OR UPDATE ON public.external_services FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: financial_resource_types audit_trigger_financial_resource_types; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_financial_resource_types AFTER INSERT OR DELETE OR UPDATE ON public.financial_resource_types FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: invoice_commitment_notes audit_trigger_invoice_commitment_notes; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_invoice_commitment_notes AFTER INSERT OR DELETE OR UPDATE ON public.invoice_commitment_notes FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: invoices audit_trigger_invoices; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_invoices AFTER INSERT OR DELETE OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: job_titles audit_trigger_job_titles; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_job_titles AFTER INSERT OR DELETE OR UPDATE ON public.job_titles FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: management_team_members audit_trigger_management_team_members; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_management_team_members AFTER INSERT OR DELETE OR UPDATE ON public.management_team_members FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: payments audit_trigger_payments; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_payments AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: planning_team_members audit_trigger_planning_team_members; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_planning_team_members AFTER INSERT OR DELETE OR UPDATE ON public.planning_team_members FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: roles audit_trigger_roles; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_roles AFTER INSERT OR DELETE OR UPDATE ON public.roles FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: supplier_addresses audit_trigger_supplier_addresses; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_supplier_addresses AFTER INSERT OR DELETE OR UPDATE ON public.supplier_addresses FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: supplier_contacts audit_trigger_supplier_contacts; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_supplier_contacts AFTER INSERT OR DELETE OR UPDATE ON public.supplier_contacts FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: suppliers audit_trigger_suppliers; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_suppliers AFTER INSERT OR DELETE OR UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: team_members audit_trigger_team_members; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_team_members AFTER INSERT OR DELETE OR UPDATE ON public.team_members FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: users audit_trigger_users; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_trigger_users AFTER INSERT OR DELETE OR UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.fn_audit_record_change();


--
-- Name: assignments fk_rails_0028583927; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT fk_rails_0028583927 FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: commitment_notes fk_rails_037016046d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commitment_notes
    ADD CONSTRAINT fk_rails_037016046d FOREIGN KEY (contract_id) REFERENCES public.contracts(id);


--
-- Name: contracts fk_rails_1f8a9dfdaa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT fk_rails_1f8a9dfdaa FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: commitment_notes fk_rails_3d8b4874f6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.commitment_notes
    ADD CONSTRAINT fk_rails_3d8b4874f6 FOREIGN KEY (financial_resource_type_id) REFERENCES public.financial_resource_types(id);


--
-- Name: planning_team_members fk_rails_4ff262624c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planning_team_members
    ADD CONSTRAINT fk_rails_4ff262624c FOREIGN KEY (team_member_id) REFERENCES public.team_members(id);


--
-- Name: contract_plans fk_rails_8b1c91dfc5; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_plans
    ADD CONSTRAINT fk_rails_8b1c91dfc5 FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- Name: invoice_commitment_notes fk_rails_8b9d8a8d37; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_commitment_notes
    ADD CONSTRAINT fk_rails_8b9d8a8d37 FOREIGN KEY (commitment_note_id) REFERENCES public.commitment_notes(id);


--
-- Name: planning_team_members fk_rails_8f4e9a8ca2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planning_team_members
    ADD CONSTRAINT fk_rails_8f4e9a8ca2 FOREIGN KEY (contract_plan_id) REFERENCES public.contract_plans(id);


--
-- Name: payments fk_rails_9215ad6069; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT fk_rails_9215ad6069 FOREIGN KEY (contract_id) REFERENCES public.contracts(id);


--
-- Name: management_team_members fk_rails_9c4af60e82; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.management_team_members
    ADD CONSTRAINT fk_rails_9c4af60e82 FOREIGN KEY (contract_management_role_id) REFERENCES public.contract_management_roles(id);


--
-- Name: team_members fk_rails_a031c2c985; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT fk_rails_a031c2c985 FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- Name: management_team_members fk_rails_a28456fd87; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.management_team_members
    ADD CONSTRAINT fk_rails_a28456fd87 FOREIGN KEY (team_member_id) REFERENCES public.team_members(id);


--
-- Name: assignments fk_rails_aa6b76dac2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT fk_rails_aa6b76dac2 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: invoices fk_rails_ab0e305d56; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT fk_rails_ab0e305d56 FOREIGN KEY (payment_id) REFERENCES public.payments(id);


--
-- Name: supplier_addresses fk_rails_bba816c635; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_addresses
    ADD CONSTRAINT fk_rails_bba816c635 FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: supplier_contacts fk_rails_c927780bfd; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_contacts
    ADD CONSTRAINT fk_rails_c927780bfd FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: invoice_commitment_notes fk_rails_cef15c4eee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoice_commitment_notes
    ADD CONSTRAINT fk_rails_cef15c4eee FOREIGN KEY (invoice_id) REFERENCES public.invoices(id);


--
-- Name: contracts fk_rails_ded32cf5c8; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT fk_rails_ded32cf5c8 FOREIGN KEY (contract_plan_id) REFERENCES public.contract_plans(id);


--
-- Name: team_members fk_rails_df32470975; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT fk_rails_df32470975 FOREIGN KEY (job_title_id) REFERENCES public.job_titles(id);


--
-- Name: management_team_members fk_rails_e6372cb4c3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.management_team_members
    ADD CONSTRAINT fk_rails_e6372cb4c3 FOREIGN KEY (contract_id) REFERENCES public.contracts(id);


--
-- Name: contract_plans fk_rails_f16fa1ef84; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contract_plans
    ADD CONSTRAINT fk_rails_f16fa1ef84 FOREIGN KEY (contract_type_id) REFERENCES public.contract_types(id);


--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20260415180759'),
('20260410203840'),
('20260408230256'),
('20260407212113'),
('20260323195135'),
('20260316213047'),
('20260311182835'),
('20260311182827'),
('20260311182810'),
('20260310172453'),
('20260309210312'),
('20260309210311'),
('20260309210310'),
('20260306204304'),
('20260303213511'),
('20260302192942'),
('20260302151350'),
('20260302150604'),
('20260226214525'),
('20260226150516'),
('20260226150513'),
('20260226142657'),
('20260226142655'),
('20260226133936'),
('20260209212749'),
('20260206174741'),
('20251105200136'),
('20251028215437'),
('20251028215429'),
('20251028215418'),
('20251028214325'),
('20251028213915'),
('20251028212030');

