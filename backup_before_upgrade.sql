--
-- PostgreSQL database dump
--

\restrict lIVTUCpLbeeZsMbBDu8bqZOUP36WwVLCMT7IxYJGMzsQom4H4ngb6hXbDBg1ScL

-- Dumped from database version 18.6 (Debian 18.6-1.pgdg13+2)
-- Dumped by pg_dump version 18.6 (Debian 18.6-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


--
-- Name: category; Type: TYPE; Schema: public; Owner: user
--

CREATE TYPE public.category AS ENUM (
    'BANKING_PRODUCT',
    'PAYMENT_SERVICE',
    'UX_MECHANICS',
    'PARTNERSHIP',
    'REGULATION',
    'MARKET',
    'BANK'
);


ALTER TYPE public.category OWNER TO "user";

--
-- Name: sourcetype; Type: TYPE; Schema: public; Owner: user
--

CREATE TYPE public.sourcetype AS ENUM (
    'RSS',
    'WEB',
    'API'
);


ALTER TYPE public.sourcetype OWNER TO "user";

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO "user";

--
-- Name: clusteritems; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.clusteritems (
    cluster_id integer NOT NULL,
    publication_id integer NOT NULL,
    is_primary boolean DEFAULT false NOT NULL,
    id integer NOT NULL
);


ALTER TABLE public.clusteritems OWNER TO "user";

--
-- Name: clusteritems_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.clusteritems_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clusteritems_id_seq OWNER TO "user";

--
-- Name: clusteritems_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.clusteritems_id_seq OWNED BY public.clusteritems.id;


--
-- Name: digests; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.digests (
    title text NOT NULL,
    target_role_id integer NOT NULL,
    id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.digests OWNER TO "user";

--
-- Name: digests_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.digests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.digests_id_seq OWNER TO "user";

--
-- Name: digests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.digests_id_seq OWNED BY public.digests.id;


--
-- Name: digestsignals; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.digestsignals (
    digest_id integer NOT NULL,
    signal_id integer NOT NULL,
    id integer NOT NULL
);


ALTER TABLE public.digestsignals OWNER TO "user";

--
-- Name: digestsignals_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.digestsignals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.digestsignals_id_seq OWNER TO "user";

--
-- Name: digestsignals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.digestsignals_id_seq OWNED BY public.digestsignals.id;


--
-- Name: publicationclusters; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.publicationclusters (
    primary_publication_id integer NOT NULL,
    id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.publicationclusters OWNER TO "user";

--
-- Name: publicationclusters_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.publicationclusters_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.publicationclusters_id_seq OWNER TO "user";

--
-- Name: publicationclusters_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.publicationclusters_id_seq OWNED BY public.publicationclusters.id;


--
-- Name: rawpublications; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.rawpublications (
    source_id integer NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    url character varying(255) NOT NULL,
    embedded public.vector(1536),
    published_at timestamp with time zone,
    id integer NOT NULL
);


ALTER TABLE public.rawpublications OWNER TO "user";

--
-- Name: rawpublications_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.rawpublications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rawpublications_id_seq OWNER TO "user";

--
-- Name: rawpublications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.rawpublications_id_seq OWNED BY public.rawpublications.id;


--
-- Name: signals; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.signals (
    cluster_id integer NOT NULL,
    category public.category NOT NULL,
    headline character varying(255) NOT NULL,
    hotness double precision NOT NULL,
    why_now text NOT NULL,
    summary text NOT NULL,
    draft text NOT NULL,
    confidence_score double precision NOT NULL,
    id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.signals OWNER TO "user";

--
-- Name: signals_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.signals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.signals_id_seq OWNER TO "user";

--
-- Name: signals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.signals_id_seq OWNED BY public.signals.id;


--
-- Name: signalsources; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.signalsources (
    signal_id integer NOT NULL,
    publication_id integer NOT NULL,
    id integer NOT NULL
);


ALTER TABLE public.signalsources OWNER TO "user";

--
-- Name: signalsources_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.signalsources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.signalsources_id_seq OWNER TO "user";

--
-- Name: signalsources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.signalsources_id_seq OWNED BY public.signalsources.id;


--
-- Name: sources; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.sources (
    name character varying(50) NOT NULL,
    source_type public.sourcetype NOT NULL,
    url character varying(255) NOT NULL,
    reliability_score double precision NOT NULL,
    id integer NOT NULL,
    api_url character varying(500)
);


ALTER TABLE public.sources OWNER TO "user";

--
-- Name: sources_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.sources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sources_id_seq OWNER TO "user";

--
-- Name: sources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.sources_id_seq OWNED BY public.sources.id;


--
-- Name: targetroles; Type: TABLE; Schema: public; Owner: user
--

CREATE TABLE public.targetroles (
    name character varying(50) NOT NULL,
    id integer NOT NULL
);


ALTER TABLE public.targetroles OWNER TO "user";

--
-- Name: targetroles_id_seq; Type: SEQUENCE; Schema: public; Owner: user
--

CREATE SEQUENCE public.targetroles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.targetroles_id_seq OWNER TO "user";

--
-- Name: targetroles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: user
--

ALTER SEQUENCE public.targetroles_id_seq OWNED BY public.targetroles.id;


--
-- Name: clusteritems id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.clusteritems ALTER COLUMN id SET DEFAULT nextval('public.clusteritems_id_seq'::regclass);


--
-- Name: digests id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digests ALTER COLUMN id SET DEFAULT nextval('public.digests_id_seq'::regclass);


--
-- Name: digestsignals id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digestsignals ALTER COLUMN id SET DEFAULT nextval('public.digestsignals_id_seq'::regclass);


--
-- Name: publicationclusters id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.publicationclusters ALTER COLUMN id SET DEFAULT nextval('public.publicationclusters_id_seq'::regclass);


--
-- Name: rawpublications id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.rawpublications ALTER COLUMN id SET DEFAULT nextval('public.rawpublications_id_seq'::regclass);


--
-- Name: signals id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signals ALTER COLUMN id SET DEFAULT nextval('public.signals_id_seq'::regclass);


--
-- Name: signalsources id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signalsources ALTER COLUMN id SET DEFAULT nextval('public.signalsources_id_seq'::regclass);


--
-- Name: sources id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.sources ALTER COLUMN id SET DEFAULT nextval('public.sources_id_seq'::regclass);


--
-- Name: targetroles id; Type: DEFAULT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.targetroles ALTER COLUMN id SET DEFAULT nextval('public.targetroles_id_seq'::regclass);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.alembic_version (version_num) FROM stdin;
f00631a73720
\.


--
-- Data for Name: clusteritems; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.clusteritems (cluster_id, publication_id, is_primary, id) FROM stdin;
\.


--
-- Data for Name: digests; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.digests (title, target_role_id, id, created_at) FROM stdin;
\.


--
-- Data for Name: digestsignals; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.digestsignals (digest_id, signal_id, id) FROM stdin;
\.


--
-- Data for Name: publicationclusters; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.publicationclusters (primary_publication_id, id, created_at) FROM stdin;
\.


--
-- Data for Name: rawpublications; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.rawpublications (source_id, title, content, url, embedded, published_at, id) FROM stdin;
1	Мосгорсуд смягчил приговор учредителю ООО «Диаком» Дыбе по делу о мошенничестве	Мосгорсуд признал обоснованным обвинительный приговор, вынесенный по делу о хищении средств, выделенных в 2018 году на развитие интернет-сайта Управления делами президента (УДП). Сроки получили учредитель ООО «Диаком» Игорь Дыба и экс-сотрудница ООО «Лаборатория творчества» Рита Мазурова, обжаловал решение Тверского суда только первый.	https://www.kommersant.ru/doc/9025047	\N	2026-10-12 11:53:19+00	1
1	Илон Маск стал крупнейшим донором республиканцев в борьбе за Конгресс	Илон Маск стал крупнейшим донором Республиканской партии, выделив более $275 млн на ключевые гонки ноябрьских промежуточных выборов по всей стране. Об этом сообщает FT со ссылкой на заявление представителя партии.	https://www.kommersant.ru/doc/9025038	\N	2026-10-12 11:52:03+00	2
1	Минцифры анонсировало меры поддержки строительства дата-центров	Минцифры до конца года проработает меры поддержки строительства центров обработки данных (ЦОД), сообщил глава ведомства Максут Шадаев. Речь, по его словам, идет в том числе о механизмах льготного кредитования.	https://www.kommersant.ru/doc/9025045	\N	2026-10-12 11:44:53+00	3
1	«Яндекс» предупредил о мошенниках на фоне сбоев сервисов	Yandex Cloud предупредила пользователей о возможных мошеннических атаках на фоне недавних сбоев в работе сервисов «Яндекса». Из-за проблем с дата-центрами злоумышленники стали активнее рассылать фишинговые письма, пытаясь получить доступ к учетным записям и платежным данным.	https://www.kommersant.ru/doc/9025046	\N	2026-10-12 11:44:33+00	4
1	Индекс Мосбиржи вырос на 3%	Российский рынок акций завершил основную сессию понедельника ростом более чем на 3%, оставшись немного ниже 2400 пунктов по индексу Мосбиржи. Рублевый индикатор к закрытию основных торгов прибавил 3,12% и составил 2393,83 пункта, долларовый РТС вырос на 4,34%, до 898,65 пункта.	https://www.kommersant.ru/doc/9025043	\N	2026-10-12 11:41:36+00	5
1	Минобороны открыло разработчикам доступ к архиву видео с дронов	Министерство обороны РФ открыло более чем 40 разработчикам беспилотных систем доступ к общему архиву видеозаписей боевого применения дронов для обучения нейросетей. В ведомстве уверены, что создание единой базы облегчит подготовку алгоритмов на материалах применения разных типов беспилотников.	https://www.kommersant.ru/doc/9025042	\N	2026-10-12 11:38:45+00	6
1	Комитет Госдумы по молодежной политике провел первое заседание в новом составе	Комитет Госдумы по молодежной политике 12 октября впервые собрался в значительно обновленном после выборов составе. Он теперь почти на две трети состоит из участников боевых действий, но на первом заседании обошлось без фронтовой романтики: депутаты обсуждали «молодежную» составляющую проекта федерального бюджета на 2027 год и предстоящую трехлетку в целом.	https://www.kommersant.ru/doc/9025040	\N	2026-10-12 11:28:41+00	7
1	Росавиация разрешила увеличить срок службы SSJ-100 до 20 лет // Росавиация одобрила расширение назначенного ресурса самолетов SSJ-100 до 20 лет	Самолеты SSJ-100 с двигателями SaM146 (выпущены до 2022 года) и с увеличенной дальностью получили одобрение главного изменения (ОГИ) типовой конструкции. Назначенный ресурс самолетов будет расширен, сообщила пресс-служба Росавиации.	https://www.kommersant.ru/doc/9025035	\N	2026-10-12 11:18:15+00	8
1	Банк «Яндекса» временно не будет начислять проценты за просрочку по кредиту	«Яндекс Банк» не будет начислять проценты за просрочку платежей по кредиту и «Супер Сплиту» до тех пор, пока работа сервисов не восстановится. Условия погашения на этот период также меняться не будут.	https://www.kommersant.ru/doc/9025021	\N	2026-10-12 11:17:44+00	9
1	После атак на ЦОДы «Яндекса» часть рекламодателей остановила работу в «Директе»	Некоторые рекламодатели решили полностью остановить свои кампании в «Яндекс Директе». В то же время бизнес стал больше интересоваться альтернативными инструментами, например «VK Рекламой», у которой за последние несколько дней стоимость аукциона выросла на 15–20%.	https://www.kommersant.ru/doc/9025033	\N	2026-10-12 11:15:27+00	10
1	Независимые АЗС предупредили о риске неравного доступа к бензину «Евро-5»	Независимые операторы АЗС опасаются, что новый порядок продажи топлива пониженных экологических классов усилит неравенство на рынке. По их мнению, нефтекомпании могут снабжать собственные сети бензином К5 (допустимая массовая доля серы не более 10 мг/кг), тогда как частным заправкам придется закупать топливо более низких классов, пишет «Ъ».	https://www.kommersant.ru/doc/9025032	\N	2026-10-12 11:13:32+00	11
1	Рэпера P. Diddy вывезли из тюрьмы с травмой головы	Американского рэп-исполнителя Шона Комбса, известного как P. Diddy, вывезли из федеральной тюрьмы для оказания медицинской помощи из-за травмы головы, сообщает TMZ. По данным источников издания в тюрьме Форт-Дикс в Нью-Джерси, это произошло 10 октября около часа ночи.	https://www.kommersant.ru/doc/9025013	\N	2026-10-12 11:02:44+00	12
1	Продажу бензина «Евро-2», «Евро-3» и «Евро-4» могут разрешить только на бирже	Оптовую продажу топлива экологических классов «Евро-2», «Евро-3» и «Евро-4» могут разрешить только на Петербургской бирже — с минимальным шагом 0,1% и по цене ниже биржевого индекса для топлива «Евро-5». Поручение подготовить такие поправки к постановлению правительства дано Минэнерго и Федеральной антимонопольной службе (ФАС).	https://www.kommersant.ru/doc/9025023	\N	2026-10-12 10:54:29+00	13
1	Федеральные операторы связи предлагают регионам перейти на сервисные договоры	“Ъ” узнал, что федеральные операторы связи рассылают региональным провайдерам предложения переходить на «сервисные договоры». В такой схеме крупные операторы заберут себе инфраструктуру и абонентскую базу провайдеров, а последним останется 30–40% выручки.	https://www.kommersant.ru/doc/9025016	\N	2026-10-12 10:53:39+00	14
1	В Москве пройдет парфюмерно-косметическая выставка InterCHARM	С 14 по 17 октября в залах павильона №3 «Крокус Экспо» пройдет 33-я Международная выставка парфюмерно-косметической отрасли InterCHARM. Организаторы ожидают более 1,7 тыс. компаний из 30 стран и свыше 100 тыс. посетителей из всех регионов России.	https://www.kommersant.ru/doc/9025012	\N	2026-10-12 10:37:13+00	15
2	Итоги торгов на Мосбирже 12 октября	Главный бенчмарк российского фондового рынка по итогам основной сессии в понедельник, 12 октября, вырос на 3,12% до 2393,83 пункта. Его долларовый аналог индекс РТС увеличился на 4,34% и составил 898,65 пункта.	https://www.vedomosti.ru/investments/articles/2026/10/12/1236461-itogi-torgov	\N	2026-10-12 10:29:06+00	16
2	Проактивная забота: в Сбере можно подключить функцию автоматического зачисления соцвыплат	В приложении «СберБанк Онлайн» появилась функция, которая поможет быстрее и проще получать государственные пособия и пенсии, особенно если жизненные обстоятельства складываются непросто. Теперь прямо в мобильном сервисе можно заранее выбрать счет в Сбере для зачисления всех социальных выплат. Сделать это достаточно один раз – и если возникнет ситуация, предполагающая получение таких выплат, деньги поступят автоматически на указанные реквизиты.	https://www.vedomosti.ru/special/2026/10/12/proaktivnaya-zabota-v-sbere-mozhno-podklyuchit-funktsiyu-avtomaticheskogo-zachisleniya-sotsviplat-erid-2VfnxxCuKzc	\N	2026-10-12 08:49:25+00	17
2	«Автостат» обновил данные по продажам автомобилей за сентябрь и три квартала	Продажи новых легковых автомобилей в России в сентябре составили 122 771 шт., следует из данных совместного предприятия (СП) аналитического агентства «Автостат» и системы электронных паспортов от 12 октября.	https://www.vedomosti.ru/business/articles/2026/10/12/1236361-prodazham-avtomobilei	\N	2026-10-12 06:00:00+00	18
2	Что вошло в 22-й пакет санкций Евросоюза против России	Европейский союз (ЕС) утвердил 22-й пакет санкций против России, включив в ограничительные списки около 1600 физических и юридических лиц. Об этом сообщила глава европейской дипломатии Кая Каллас по итогам встречи министров иностранных дел стран ЕС 12 октября.	https://www.vedomosti.ru/politics/articles/2026/10/12/1236336-chto-voshlo	\N	2026-10-12 05:04:14+00	19
2	Утренний звон по рынку акций 12 октября	Российский рынок акций начал понедельник уверенным ростом. По состоянию на 09:15 мск индекс Мосбиржи вырос по отношению к закрытию предыдущего дня на 3,22% и составил 2395,96. Индекс РТС вырос на 3,21% и составил 888,97.	https://www.vedomosti.ru/investments/articles/2026/10/12/1236195-utrennii-zvon	\N	2026-10-11 23:18:01+00	20
2	Какой ущерб бизнесу могли принести атаки на дата-центры «Яндекса»	Аналитики оценили ущерб от сбоя сервисов «Яндекса» в выходные. 11 октября объект компании во Владимире подвергся атаке беспилотников. Этот удар стал третьим за последнюю неделю. БПЛА атаковали центры обработки данных (ЦОД) в Сасове (Рязанская область) и Калуге 8 и 9 октября.	https://www.vedomosti.ru/business/articles/2026/10/12/1236177-kakoi-uscherb-biznesu	\N	2026-10-11 20:35:28+00	21
1	МЧС: экипаж севшего на мель сухогруза Sunny Faith не запрашивал помощи	На борту севшего на мель у берегов поселка Янтарный в Калининградской области сухогруза Sunny Faith остаются 19 человек. У них есть достаточный запас еды и воды, а помощь спасателей они не запрашивали.	https://www.kommersant.ru/doc/9024955	\N	2026-10-12 10:05:26+00	44
2	Могут ли у «дизельной сделки» с США быть последствия для конфликта на Украине	Внезапная новость о сделке между Москвой и Вашингтоном о поставке российского дизеля общим объемом в 3 млн т сильно взволновала Украину и ее союзников в Европе. Первым о сделке после телефонного разговора с президентом России Владимиром Путиным сообщил президент США Дональд Трамп в соцсети Truth Social 9 октября, упомянув «немедленную поставку» свыше 300 000 т дизтоплива. Еще 500 000 т, по его словам, планируется поставить в течение ноября, а затем – еще 1 млн т.	https://www.vedomosti.ru/politics/articles/2026/10/12/1236145-mogut-li-u-dizelnoi-sdelki-bit-posledstviya	\N	2026-10-11 14:12:33+00	22
2	Почему бизнес в три раза нарастил долг перед государством за шесть лет	Объем не погашенной в срок дебиторской задолженности по выданным государством авансам вырос более чем в 3 раза за шесть лет: с 477,2 млрд руб. в 2020 г. до 1,5 трлн руб. по итогам 2025 г., следует из заключения Счетной палаты на отчет об исполнении федерального бюджета за 2025 г. За прошлый год показатель вырос на 182 млрд руб., или на 13,6%, обратил внимание председатель Счетной палаты Борис Ковальчук в ходе заседания комитета Госдумы по бюджету и налогам 9 октября.	https://www.vedomosti.ru/economics/articles/2026/10/12/1236122-biznes-narastil-dolg-pered-gosudarstvom	\N	2026-10-11 14:11:57+00	23
2	В России появится сеть центров реабилитации для ветеранов с тяжелыми ранениями	В Подмосковье прошло выездное заседание попечительского совета государственного фонда «Защитники Отечества». Его провели на базе центра образования, ресоциализации и медицинской реабилитации Российского государственного социального университета (РГСУ) «Чайковский». Здесь проходят восстановление ветераны спецоперации, перенесшие ампутацию конечностей. Как рассказала председатель фонда, статс-секретарь – заместитель министра обороны Анна Цивилева, в центре их обучают пользоваться протезами на самом бытовом уровне. По словам губернатора Московской области Андрея Воробьева, в «Чайковском» ветераны «встают на ноги». В дальнейшем центры такого типа планируется открыть в каждом федеральном округе, сообщили в пресс-службе фонда. Конкретные сроки их открытия пока не называются. Как проходит реабилитация и что помогает ветеранам возвращаться к полноценной жизни, узнал корреспондент «Ведомостей».	https://www.vedomosti.ru/society/articles/2026/10/12/1236149-set-tsentrov-reabilitatsii	\N	2026-10-11 14:11:15+00	24
2	Как изменились рейтинги парламентских партий после выборов	Ведущие социологические службы опубликовали первые электоральные рейтинги парламентских партий после выборов в Госдуму. По данным опроса ФОМа, проведенного со 2 по 4 октября, за «Единую Россию» (ЕР) готовы проголосовать 38% избирателей (показатель вырос на 1 п. п. с 13 сентября), за КПРФ – 15% (+5 п. п.), у ЛДПР – 9% (-1 п. п.), за НЛ – 8% (+2 п. п.), за «Справедливую Россию» (СР) – 3% (не изменился).	https://www.vedomosti.ru/politics/articles/2026/10/12/1236135-reitingi-parlamentskih-partii	\N	2026-10-11 14:10:53+00	25
2	Какие законопроекты уже успели внести в Госдуму	Первый после выборов законопроект был внесен в Госдуму 22 сентября, через день после завершения единого дня голосования. Субъектами законодательной инициативы об установлении максимально допустимой доли собственных расходов граждан на оплату жилищно-коммунальных услуг в совокупном доходе семьи в размере не более 10% стали члены фракции «Справедливой России» (СР) во главе со своим лидером Сергеем Мироновым. При этом на публике с конца августа он так и не появлялся. Соавторами законопроекта значатся в том числе не прошедшие в девятый созыв справороссы Николай Новичков, Михаил Делягин и Дмитрий Гусев.	https://www.vedomosti.ru/politics/articles/2026/10/12/1236127-kakie-zakonoproekti-uspeli-vnesti-v-gosdumu	\N	2026-10-11 14:10:29+00	26
2	Среди ректоров ведущих вузов преобладают управленцы с академическим прошлым	Более половины ректоров ведущих и опорных университетов РФ (51%, или 63 руководителя) относятся к категории профессиональных управленцев. Это преимущественно внешние назначенцы, сочетающие академическое прошлое с опытом работы в органах власти, министерствах или региональных администрациях. Наиболее распространенная возрастная группа среди них – 45–54 года.	https://www.vedomosti.ru/society/articles/2026/10/12/1236126-upravlentsi-s-akademicheskim-proshlim	\N	2026-10-11 14:10:02+00	27
1	Договоренности президентов РФ и США о дизеле привели к резкому укреплению рубля	Новую неделю рубль начал с уверенного укрепления позиций против ведущих мировых валют. По данным «МФД-Инфоцентр», в самом начале дня курс доллара опускался до отметки 83,71 руб./$, что на 1,39 руб.	https://www.kommersant.ru/doc/9024986	\N	2026-10-12 10:00:32+00	45
2	ЦБ уточнил расчеты ставки по семейной ипотеке после завершения господдержки	Банки смогут увеличивать ставку по семейной ипотеке после истечения субсидируемого государством срока в 15 лет не более чем на 4 процентных пункта (п. п.). Но она не может превышать ключевую ставку на тот момент плюс 3 п. п. или плюс 3,5 п. п., если это кредит для строительства индивидуальных жилых домов (ИЖС). Об этом сообщил Банк России в информационном письме для банков 9 октября. Максимальный срок субсидирования льготной ставки до 15 лет появился в новых условиях программы, которые заработали с 1 октября.	https://www.vedomosti.ru/finance/articles/2026/10/12/1236125-tsb-utochnil-rascheti-stavki	\N	2026-10-11 14:09:04+00	28
2	Специалисты с высшим образованием все чаще работают по профилю подготовки	Специалисты с высшим образованием все чаще сосредоточены в отдельных отраслях экономики. Средний коэффициент отраслевой концентрации, отражающий максимальную долю специалистов одного направления подготовки, работающих в одной отрасли, увеличился с 39% в 2020 г. почти до 45% в 2025 г. Об этом говорится в исследовании РАНХиГС, с которым ознакомились «Ведомости».	https://www.vedomosti.ru/economics/articles/2026/10/12/1236124-spetsialisti-s-visshim-obrazovaniem	\N	2026-10-11 14:08:39+00	29
2	Минцифры обсуждает новые правила для виртуальных операторов	Минцифры прорабатывает с телекомоператорами новые требования к виртуальным мобильным операторам связи (MVNO, Mobile Virtual Network Operator), особенно к банковским проектам. Речь идет о регулировании тарифов на услуги связи между владельцем физической сети (хост-оператором) и виртуальным оператором, который арендует эту инфраструктуру. Об этом министр цифрового развития Максут Шадаев рассказал на пленарной сессии форума «Цифровые решения».	https://www.vedomosti.ru/technology/articles/2026/10/12/1236144-novie-pravila-dlya-virtualnih-operatorov	\N	2026-10-11 14:06:46+00	30
3	Таинственная компания начала выплачивать долги российского «убийцы Starlink». Он брал кредиты почти под 30%	Долг перед налоговой российского «убийцы Starlink» – АО «СР Спейс» – погасила новая структура с уставным капиталом 8,2 млрд руб. Планировавшая запускать спутники и ракеты частная компания банкротится, она попала под санкции и кредитовалась в Сбербанке под 28,5% годовых. Эксперты считают, что за таинственной компанией, ставшей новым кредитором вместо ФНС, может скрываться или покупатель активов, или спаситель основателя Олега Мансурова, которого хотят привлечь к субсидиарной ответственности по долгам несостоявшейся «космической империи».	https://www.cnews.ru/news/top/2026-10-12_tainstvennaya_kompaniya_s	\N	2026-10-12 08:07:00+00	31
3	Микроэлектронная мегакорпорация России обогатилась на 100 миллиардов	Уставный капитал юрлица «Объединенной микроэлектронной\nкорпорации» — ООО «Интегральные системы» вырос на 110,43 млрд рублей и достиг\n154,6 млрд. Эксперты считают, что средства пойдут на интеграцию «НМ-Теха» и развитие группы «Элемент».	https://www.cnews.ru/news/top/2026-10-12_chipovaya_megakorporatsiya_rossii	\N	2026-10-12 07:11:00+00	32
3	Программист создал сервис для отслеживания полицейских машин, и полиция приехала к нему на дом	Из-за угрозы конфиденциальности данных полиция заинтересовалась проектом канадского инженера, создавшего систему, фиксирующую перемещение только полицейских машин. Она использует ту же технологию и создана в ответ на размещение камер американской компании Flock Safety, скандально известной протестами по поводу слежки за гражданами.	https://www.cnews.ru/news/top/2026-10-12_politsiya_prishla_k_it-shniku	\N	2026-10-12 07:08:00+00	33
3	Производителя военных средств связи национализируют, потому что совладелец оказался иностранным гражданином	Арбитражный суд Москвы начал разбирательства об обращении в собственность государства «Уральских заводов», производителя средств профессиональной радиосвязи для иловых структур. Генпрокуратура выяснила, что один из совладельцев предприятия Андрей Перепелица является гражданином Молдавии, что недопустимо для стратегически важных предприятий.	https://www.cnews.ru/news/top/2026-10-12_proizvoditelya_voennyh_sredstv	\N	2026-10-12 05:54:00+00	34
1	Google предстала перед судом во Франции из-за фальшивых отзывов о замке	Компания Google предстала перед судом в Бургундии из-за поддельных отзывов о замке Шато де Балльер, сообщает Le JSL. Гостевой дом обвиняет компанию в недостаточной модерации отзывов «клиентов», которые на самом деле никогда не пользовались услугами заведения.	https://www.kommersant.ru/doc/9024968	\N	2026-10-12 09:54:23+00	46
3	Иностранные графические процессоры допустят к работе на критической инфраструктуре и госсистемах России из-за отсутствия отечественных	Российская профильная рабочая группа в составе правительственной подкомиссии предложила использовать иностранные ИИ-решения в доверенных программно-аппаратных комплексах, на которых в России работают значимые объекты критической информационной инфраструктуры и госинформсистемы. Также рабочая группа обращает внимание на проблему совместимости иностранного оборудования и отечественного ПО. В Минцифры отмечают, что подобное предложение необходимо согласовать со всеми профильными ведомствами, не забывая о соблюдении требований кибербезопасности.	https://www.cnews.ru/news/top/2026-10-12_inostrannye_graficheskie	\N	2026-10-12 04:42:00+00	35
1	Новак: компании из России ведут переговоры о поставках дизеля	Российские нефтяные компании уже обсуждают поставки дизеля с покупателями сырья, сообщил вице-премьер Александр Новак. Вопрос также обсуждают министерства энергетики России и США.	https://www.kommersant.ru/doc/9025048	\N	2026-10-12 12:09:47+00	36
1	«Сбер» подал иск о банкротстве «Евротранса»	«Сбер» подал иск о признании ПАО «Евротранс» (управляет сетью АЗС под брендом «Трасса») банкротом, следует из картотеки арбитражных дел. 29 сентября «Сбер» и банк «Россия» повторно уведомили о намерении обратиться в суд с заявлениями о признании «Евротранс» банкротом.	https://www.kommersant.ru/doc/9025050	\N	2026-10-12 12:07:37+00	37
1	Майка Майкла Джордана продана за рекордные $14 млн	Игровая джерси легендарного американского баскетболиста Майкла Джордана с автографом, в которой он выступал в выездном матче финала Национальной баскетбольной ассоциации (НБА) 1998 года, была продана в частном порядке за $14 млн, сообщает Associated Press со ссылкой на аукционный дом Hunt Auctions. Сделка называется самой дорогой для предметов баскетбольной атрибутики.	https://www.kommersant.ru/doc/9024998	\N	2026-10-12 10:32:42+00	38
1	Чемпионат России по футболу выделяется плотностью своей верхушки	Одной из самых любопытных черт нынешнего чемпионата России по футболу стала плотность его таблицы — и в той нише, в которой борются не за медали, а за то, чтобы не иметь проблем с сохранением места в высшем дивизионе, и, главное, в верхней ее части. Даже по меркам турнира, приучившего в период международной изоляции к драке до золота до последнего тура, она исключительная.	https://www.kommersant.ru/doc/9025005	\N	2026-10-12 10:27:21+00	39
1	СВР РФ обвинила Еврокомиссию в организации кампании против «Росатома»	Пресс-бюро СВР РФ 12 октября выступило со специальным заявлением по ситуации вокруг «Пакш-2». В сообщении сказано, что, по имеющейся у службы информации, главным «заказчиком» развернутой в Европе «грязной информационной кампании» против корпорации «Росатом» и строительства с ее участием АЭС в Венгрии является руководство Еврокомиссии, а именно — ее председатель Урсула фон дер Ляйен, поставившая перед своим аппаратом задачу заставить новое венгерское правительство отказаться от сотрудничества с Россией.	https://www.kommersant.ru/doc/9025004	\N	2026-10-12 10:25:48+00	40
1	В России временно приостановили онлайн-запись на получение британской визы	Онлайн-запись на подачу документов для получения виз Великобритании временно приостановлена с 12 октября. Ограничения связаны с техническими работами в системе визового оператора VFS Global.	https://www.kommersant.ru/doc/9024997	\N	2026-10-12 10:16:54+00	41
1	Каллас: ЕС не может найти 10 кораблей для операции Aspides	Европейский союз столкнулся с трудностями в комплектовании флота для военно-морской операции Aspides в Красном море, заявила глава дипломатической службы ЕС Кая Каллас на пресс-конференции по итогам встречи министров иностранных дел в Люксембурге. Госпожа Каллас отметила, что поступило несколько предложений от разных стран-членов о выделении судов, но они пока эти предложения не согласованы.	https://www.kommersant.ru/doc/9025000	\N	2026-10-12 10:16:33+00	42
1	Выплата дивидендов во время банкротного моратория дошла до Верховного суда	Верховный суд (ВС) РФ решит, может ли компания не платить неустойку за период банкротного моратория, если в это время она выплачивала дивиденды. Действовавший в 2022 году мораторий не допускал инициирования банкротства и начисления штрафов со стороны кредиторов, но одновременно запрещал компаниям, находящимся под его защитой, распределять прибыль между участниками (акционерами).	https://www.kommersant.ru/doc/9024992	\N	2026-10-12 10:09:41+00	43
1	Евросоюз в пику Дональду Трампу одобрил новый 22-й пакет антироссийских санкций	12 октября главы МИДов стран ЕС утвердили 22-й пакет санкций в отношении России. В него попали почти 1,6 тыс. физических и юридических лиц, что стало крупнейшим расширением черных списков.	https://www.kommersant.ru/doc/9024971	\N	2026-10-12 09:38:48+00	47
1	В FIDE хотят сократить контроль времени в классических шахматах	Генеральная ассамблея Международной шахматной федерации (FIDE) поддержала изменения в правилах контроля времени на турнирах по классическим шахматам. Об этом сообщается на сайте организации.	https://www.kommersant.ru/doc/9024970	\N	2026-10-12 09:37:52+00	48
1	ПИК сообщил об исполнении всех предписаний ФАС	Группа компаний «ПИК» исполнила все предписания Федеральной антимонопольной службы в установленные сроки, сообщили в пресс-службе компании. Несколько часов назад ФАС возбудила административное дело и заявила о штрафах из-за монополизации доступа к интернету в жилых комплексах.	https://www.kommersant.ru/doc/9024853	\N	2026-10-12 09:19:59+00	49
1	К главе Новороссийска Андрею Кравченко и его заместителям пришли с обыском	Как стало известно “Ъ”, в администрации Новороссийска прошли оперативно-разыскные мероприятия по проверке информации о возможных противоправных действиях главы города Андрея Кравченко и его заместителей. По данным правоохранительных органов, мэр в нарушение закона согласовал строительство и ввод в эксплуатацию двух объектов.	https://www.kommersant.ru/doc/9024953	\N	2026-10-12 09:19:24+00	50
1	Начался суд над похитившими 10 млрд рублей при поставках сухпайков	Басманный райсуд Москвы приступил к рассмотрению резонансного уголовного дела о хищениях более 10 млрд руб., которые, по версии следствия, имели место при поставках сухпайков для военных Грязинским пищевым комбинатом (ГПК). Прежде чем судья Евгения Николаева начала рассматривать дело Валерия Ковалевича и Александра Михайленко, а также скончавшегося в СИЗО Игоря Котельникова (родственники не согласились на прекращение дела в связи со смертью фигуранта в СИЗО, поэтому его будут судить посмертно) в соседнем зале судья Константин Очиров вынес приговор Эльвире Смирновой.	https://www.kommersant.ru/doc/9024954	\N	2026-10-12 09:11:43+00	51
1	Совет ЕС обсудит ужесточение визового режима для граждан России	Члены Совета ЕС обсудят инициативы по ужесточению визового режима для граждан России. Заседание по этому вопросу состоится 14 октября, указано в повестке заседания Совета ЕС.	https://www.kommersant.ru/doc/9024864	\N	2026-10-12 09:06:53+00	52
1	Минобороны сообщило об ударе по складу «Новой почты» в Николаевской области	Вооруженные силы России ударили по логистическому центру «Новой почты» в Терновке Николаевской области. Об этом сообщила пресс-служба Минобороны России.	https://www.kommersant.ru/doc/9024930	\N	2026-10-12 09:01:08+00	53
1	Берлинская «Комише Опер» открыла сезон оперой «Лир» в аэропорту Темпельхоф	Берлинская «Комише Опер» открыла сезон новой постановкой своего бывшего интенданта, знаменитого и плодовитого режиссера Барри Коски. Оперу «Лир» немецкого композитора Ариберта Раймана поставили в одном из ангаров берлинского аэропорта Темпельхоф, находящегося почти в центре города и закрытого несколько лет назад.	https://www.kommersant.ru/doc/9024909	\N	2026-10-12 09:00:18+00	54
1	Лантратова предложила Вовану и Лексусу войти в Общественный совет	Уполномоченная по правам человека в России Яна Лантратова предложила пранкерам Вовану (Владимиру Кузнецову) и Лексусу (Алексею Столярову), а также блогеру Николаю Соболеву войти в состав Общественного совета при омбудсмене для проработки совместного направления «по защите прав граждан в цифровой среде». «Обсудили это на круглом столе в Доме прав человека вместе с Николаем Соболевым, Вованом и Лексусом, автором канала SimpDungeon Георгием, Марией Чадиной и Ильёй Гогуа.	https://www.kommersant.ru/doc/9024918	\N	2026-10-12 08:58:22+00	55
1	«Самолет» сообщил о штатной работе после введения санкций ЕС	ГК «Самолет» продолжает вести операционную работу в плановом режиме. Так пресс-служба застройщика прокомментировала «Ъ» попадание в санкционные списки ЕС.	https://www.kommersant.ru/doc/9024920	\N	2026-10-12 08:46:16+00	56
1	Shortparis выпустили альбом «Илиада» с вокалом умершего Николая Комягина	Николай Комягин, фронтмен Shortparis, умер в феврале. Умер рано, недосказанно, в момент, когда группа находилась на подъеме: много работала в кино, без устали гастролировала по миру.	https://www.kommersant.ru/doc/9024803	\N	2026-10-12 06:15:09+00	78
1	Трамп: Россия и Украина согласились на энергетическое перемирие	Президент США Дональд Трамп 11 октября сообщил, что Россия и Украина согласились пойти на «энергетическое перемирие», которое, по словам американского лидера, вступило в силу сразу после его заявления. Новость из Вашингтона стала неожиданностью как для Москвы, так и для Киева, которые не подтвердили договоренности об отказе от ударов по энергетическим объектам друг друга.	https://www.kommersant.ru/doc/9024927	\N	2026-10-12 08:36:51+00	57
1	«Автостат» уточнил данные по продажам новых машин в сентябре	Продажи новых легковых автомобилей в сентябре выросли на 0,1% год к году, до 122,8 тыс. штук, сообщил «Автостат» со ссылкой на данные ППК. В начале месяца агентство оценило рынок в сентябре в 115,1 тыс. штук, что на 6,2% меньше, чем годом ранее.	https://www.kommersant.ru/doc/9024898	\N	2026-10-12 08:16:04+00	58
1	Детский омбудсмен Кравченко: обеспечить Алешки продуктами пока невозможно	Обеспечить город Алешки продуктами и предметами первой необходимости пока невозможно. Об этом заявила уполномоченный по правам ребенка в Херсонской области Ирина Кравченко.	https://www.kommersant.ru/doc/9024893	\N	2026-10-12 07:59:34+00	59
1	Путин ввел безвизовый режим для граждан Вьетнама	Президент России Владимир Путин подписал указ о безвизовом въезде в РФ граждан Вьетнама на срок до 30 дней. Такой режим будет действовать до 15 октября 2027 года.	https://www.kommersant.ru/doc/9024895	\N	2026-10-12 07:57:53+00	60
1	Вышел дебютный роман Людмилы Садовниковой «Мать-и-мачеха»	«Редакция Елены Шубиной» выпускает дебютный роман Людмилы Садовниковой, рассказывающий о жизни на Урале в советские годы. Сама автор родом из Нижнего Тагила, и книга ее наследует уральским сказам Бажова и полемизирует с Толстым.	https://www.kommersant.ru/doc/9024878	\N	2026-10-12 07:49:58+00	61
1	В Азербайджане задержали 37 человек на протестах из-за запрета хиджабов в школе	В Азербайджане прошли протесты из-за закона, который предполагает запрет на ношение хиджаба в школах. МВД республики сообщило о задержании 37 человек из-за нарушения общественного порядка.	https://www.kommersant.ru/doc/9024883	\N	2026-10-12 07:47:38+00	62
1	ФНС приостановила операции по счетам МФК «Лайм-займ» после налоговой проверки	На прошлой неделе ФНС приостановила операции по банковским счетам МФК «Лайм-займ» в связи с проведением налоговой проверки. «Претензии налоговой связаны с доходом от оказания услуг информационно-технологического взаимодействия, до 2026 года освобожденным от НДС, и переквалификацией указанного дохода в доход, подлежащий налогообложению НДС»,— следует из сообщения компании.	https://www.kommersant.ru/doc/9024851	\N	2026-10-12 07:28:36+00	63
1	Патрушев уличил страны Запада в намерении блокировать Балтийское море	Помощник президента России, председатель Морской коллегии Николай Патрушев заявил, что западные страны пытаются организовать перехваты российских судов, в частности прорабатываются планы блокады Балтийского моря и ведущих в него проливов. «Страны Запада пытаются организовать перехваты наших судов: Лондон и Брюссель прорабатывают планы блокады Балтийского моря и ведущих в него проливов», — сказал Николай Патрушев во время переговоров с министром транспорта КНР Лю Вэем в Китае (цитата по «Интерфаксу»).	https://www.kommersant.ru/doc/9024866	\N	2026-10-12 07:27:23+00	64
1	Четыре российских гимнаста получили визы для участия в ЧМ в Нидерландах	Алена Глотова, Даниел Маринов, Сергей Найдин и Арсений Духно получили визы для выступления на чемпионате мира по спортивной гимнастике в Нидерландах. Об этом «РИА Новости» сообщила бывший старший тренер сборной России Валентина Родионенко.	https://www.kommersant.ru/doc/9024862	\N	2026-10-12 07:24:53+00	65
1	Саудовская Аравия пообещала военный ответ хуситам	Саудовская Аравия находится под ударом из-за вооруженного конфликта в Йемене, однако она готова пройти этот тест на устойчивость. Об этом заявил 12 октября министр энергетики королевства принц Абдель Азиз бен Сальман Аль Сауд.	https://www.kommersant.ru/doc/9024861	\N	2026-10-12 07:24:53+00	66
1	Памятник лучшему бомбардиру «Спартака» Никите Симоняну откроют 18 октября	Церемония открытия памятника в честь футболиста и тренера Никиты Симоняна состоится 18 октября. Об этом сообщил генеральный директор московского «Спартака» Сергей Некрасов.	https://www.kommersant.ru/doc/9024805	\N	2026-10-12 06:14:47+00	79
1	Нобель по экономике присужден за исследования по управлению ожиданиями	Премию Государственного банка Швеции по экономическим наукам памяти Альфреда Нобеля в 2026 году получат американцы Роберт Холл и Майкл Вудфорд — за исследования, позволившие точнее оценивать влияние бюджетной и денежной политики на потребление, выпуск и инфляцию. Первый предложил способ проверить, как ожидания будущих доходов определяют текущие расходы граждан, а также показал, почему увеличение их нынешнего дохода необязательно ведет к сопоставимому росту потребления.	https://www.kommersant.ru/doc/9024856	\N	2026-10-12 07:18:56+00	67
1	Никита Пипко объединит активы группы «Игроник» в «КИТ1217» перед IPO	Основатель рекламной группы «Игроник» Никита Пипко создал холдинг «КИТ1217», который станет объединяющей структурой для активов группы и потенциальным эмитентом при выходе на биржу. В рамках размещения рассматривается продажа 20–25% акций.	https://www.kommersant.ru/doc/9024852	\N	2026-10-12 07:14:56+00	68
1	Немецкий теннисист Александр Зверев впервые в карьере возглавит рейтинг ATP	Александр Зверев завершит текущий сезон в статусе первой ракетки мира. Сейчас немец с 9720 очками занимает второе место в рейтинге Ассоциации теннисистов-профессионалов (ATP).	https://www.kommersant.ru/doc/9024849	\N	2026-10-12 07:12:43+00	69
1	Исследователи в США описали влияние чат-ботов на развитие ИИ-психоза	Американские психиатры впервые подробно описали случаи ИИ-психоза — состояния, при котором общение с чат-ботом может спровоцировать или усилить психические расстройства, искажающие восприятие реальности. Больше половины пациентов из выборки проведенного в США исследования после общения с нейросетью впервые в жизни испытали бред или галлюцинации.	https://www.kommersant.ru/doc/9024838	\N	2026-10-12 07:00:32+00	70
1	В администрацию Новороссийска пришли с обысками // «РИА Новости»: обыски в администрации Новороссийска связаны с ФК «Черноморец»	Сотрудники правоохранительных органов пришли с обыском в мэрию Новороссийска. Они изымают документы, которые связаны с местным футбольным клубом «Черноморец», президент которого — мэр Андрей Кравченко.	https://www.kommersant.ru/doc/9024830	\N	2026-10-12 06:55:48+00	71
1	Рамзана Кадырова наградили знаком «Почетный железнодорожник»	Глава Чечни Рамзан Кадыров получил знак «Почетный железнодорожник» за значительный вклад в развитие и достижение высоких результатов в сфере железнодорожного транспорта. Награду ему вручил заместитель генерального директора ОАО «РЖД» Иван Колесников, передает ТАСС.	https://www.kommersant.ru/doc/9024835	\N	2026-10-12 06:54:18+00	72
1	Суд конфисковал активы поставщиков номеров для МВД из-за связей с польской Utal	Суд в Москве по иску Генпрокуратуры признал экстремистским объединение топ-менеджеров польской компании Utal Яцека Войцеховского и Яцека Шустака, а также бизнесмена Алексея Швечихина. Их деятельность запрещена, а аффилированные компании обращены в доход государства.	https://www.kommersant.ru/doc/9024832	\N	2026-10-12 06:51:45+00	73
1	Сотни французских супермаркетов пострадали от хакерской атаки	В ночь на 12 октября несколько сотен супермаркетов и магазинов во Франции подверглись кибератаке на холодильное оборудование, сообщает BFMTV. Пострадали более 300 магазинов крупных сетей Intermarche, Carrefour Market, Monoprix и др., а также несколько несетевых магазинов.	https://www.kommersant.ru/doc/9024823	\N	2026-10-12 06:51:39+00	74
1	Более 20 тысяч полицейских направлены на охрану школ в Польше	Власти Польши организовали круглосуточную охрану школ по всей стране после нескольких вооруженных нападений на учащихся. К охране привлечены более 20 тыс. полицейских, сообщает Reuters.	https://www.kommersant.ru/doc/9024810	\N	2026-10-12 06:36:17+00	75
1	Reuters: главы многих энергетических компаний не приехали в Эр-Рияд из-за атак хуситов	11 октября в Эр-Рияде открылась международная конференция в области энергетики WPC Energy Congress, которая проходит раз в три года. Власти Саудовской Аравии решили не отменять мероприятие, несмотря на обстрелы саудовской территории со стороны йеменских хуситов, в том числе международного аэропорта имени короля Халеда.	https://www.kommersant.ru/doc/9024773	\N	2026-10-12 06:34:19+00	76
1	Президент Казахстана Токаев досрочно распустил маслихаты всех уровней	Президент Казахстана Касым-Жомарт Токаев досрочно прекратил полномочия маслихатов всех уровней и поручил Центризбиркому провести внеочередные выборы. Их дата пока неизвестна.	https://www.kommersant.ru/doc/9024744	\N	2026-10-12 06:24:22+00	77
1	Путин расширил перечень почетных наименований для военных подразделений	Президент России Владимир Путин подписал указ, который расширяет порядок присвоения почетных наименований батальонам, ротам и другим подразделениям Вооруженных сил России. Называть их можно будет в честь государственных и военных деятелей, посмертно имеющих особые заслуги.	https://www.kommersant.ru/doc/9024786	\N	2026-10-12 06:12:48+00	80
1	Александр Овечкин забил свой первый гол в пятом матче сезона	Счет голам в своем последнем североамериканском сезоне Александр Овечкин открыл в пятом матче регулярного чемпионата НХЛ, поразив ворота «Сиэтл Кракен». «Тихий» старт стал в нынешнем десятилетии привычным для выдающегося российского форварда.	https://www.kommersant.ru/doc/9024798	\N	2026-10-12 06:10:44+00	81
1	Замгенсека ООН призвал к ответственности при применении ИИ в военной сфере	Замгенсека ООН и спецпосланник по цифровым и новым технологиям Амандип Сингх Гилл в интервью «Ъ» заявил, что мировые державы, которые применяют цифровые технологии в летальном оружии, должны руководствоваться принципами гуманности и действующим международным правом. «Мы должны помнить об ‘’оговорке Мартенса'': все, что не охвачено действующим правом, должно регулироваться принципами гуманности и требованиями общественного сознания.	https://www.kommersant.ru/doc/9024751	\N	2026-10-12 06:04:01+00	82
1	Замгенсека ООН рассказал «Ъ» о способах регулирования ИИ	ООН уже годами стремится разработать стандарты для регулирования цифровых технологий и ИИ, в частности, по всему миру. Однако сейчас государства могут опираться на уже существующие международные нормы и гуманитарное право, в том числе в военной сфере, заявил в интервью корреспонденту “Ъ” Лусине Баласян заместитель генерального секретаря ООН и спецпосланник по цифровым и новым технологиям Амандип Сингх Гилл.	https://www.kommersant.ru/doc/9024783	\N	2026-10-12 06:00:29+00	83
1	Вице-канцлер ФРГ предложил переизбрать все руководство СДПГ после отставки Бас	Вице-канцлер ФРГ и сопредседатель Социал-демократической партии Германии (СДПГ) Ларс Клингбайль предложил переизбрать весь руководящий состав партии. С этой инициативой он выступил после отставки министра труда и сопредседателя социал-демократов Бербель Бас.	https://www.kommersant.ru/doc/9024790	\N	2026-10-12 05:58:01+00	84
1	В Париже сгорел исторический рынок	Ночью в центре Парижа произошел сильный пожар на крытом продуктовом рынке Анфан-Руж (Marche des Enfants Rouges), сообщает Le Parisien. Основанный в 1615 году исторический рынок, расположенный в 3-м округе, был полностью уничтожен огнем.	https://www.kommersant.ru/doc/9024768	\N	2026-10-12 05:54:34+00	85
1	СВР назвала руководство ЕК инициатором информкампании против «Росатома»	Служба внешней разведки России сообщила, что получила сведения о развернутой против «Росатома» информационной кампании в Европе. Как отмечается в пресс-релизе СВР, глава Еврокомиссии Урсула фон дер Ляйен поставила перед своим аппаратом задачу заставить премьер-министра Венгрии Петера Мадьяра отказаться от сотрудничества с «Росатомом» по строительству АЭС «Пакш-2».	https://www.kommersant.ru/doc/9024759	\N	2026-10-12 05:45:25+00	86
1	«Реал» продлит контракт с вратарем Тибо Куртуа	Испанский футбольный клуб «Реал» достиг договоренности о продлении соглашения с бельгийским голкипером Тибо Куртуа. Об этом в социальной сети X  сообщил журналист Фабрицио Романо.	https://www.kommersant.ru/doc/9024777	\N	2026-10-12 05:45:15+00	87
1	Глава «Деловой России» предложил создать налоговый инвестиционный сертификат	Председатель «Деловой России» Алексей Репик на встрече с президентом Владимиром Путиным предложил ввести в стране налоговый инвестиционный сертификат для компаний. По его словам, организация, подтвердившая вложения в новые мощности, автоматизацию или научно-исследовательские и опытно-конструкторские работы, могла бы получить такой сертификат — например, на половину суммы инвестиций.	https://www.kommersant.ru/doc/9024771	\N	2026-10-12 05:41:44+00	88
1	Шереметьевских таксистов приговорили к длительным срокам по делу ОПС	В Химкинском горсуде Подмосковья вынесен второй приговор по делу об организованном преступном сообществе (ОПС), похищавшем средства участников СВО на территории аэропорта Шереметьево. На этот раз в зависимости от роли каждого обвинение в участии в ОПС, грабеже, разбое, вымогательстве и особо крупном мошенничестве было предъявлено группе таксистов и «зазывал» Анварджону Маллаеву, Огсену Манукяну, Юсуфу Тамалову, Денису Терехову и Артуру Юсупову.	https://www.kommersant.ru/doc/9024736	\N	2026-10-12 05:38:18+00	89
1	В Домодедово обнаружили радиоактивные часы в посылке из Израиля	Таможенники аэропорта Домодедово обнаружили в посылке из Израиля авиационные часы с повышенным уровнем радиации. Радиационный фон устройства превышал естественный показатель в 20 раз, сообщила пресс-служба ФТС.	https://www.kommersant.ru/doc/9024760	\N	2026-10-12 05:33:06+00	90
1	Росавиация увеличила ресурс SSJ-100 с иностранными комплектующими до 20 лет	Росавиация одобрила изменение типовой конструкции Sukhoi Superjet-100 (SSJ-100), выпущенных до 2022 года с иностранными комплектующими. Назначенный срок службы таких самолетов увеличен с 15 до 20 лет.	https://www.kommersant.ru/doc/9024756	\N	2026-10-12 05:29:21+00	91
1	Силуанов: бюджет на 2027-2029 годы выдержит любые колебания на мировых рынках	Бюджет России на 2027-2029 годы подготовлен с учетом устойчивости к любым сценариям на мировых рынках, заверил министр финансов Антон Силуанов. В него, в частности, заложено снижение базовой цены на нефть с $59 за баррель в 2026 году до $50 за баррель в ближайшие три года.	https://www.kommersant.ru/doc/9024746	\N	2026-10-12 05:22:49+00	92
1	Власти Грузии «изучают ситуацию» с запретом экспорта вин в Россию	Премьер-министр Грузии Ираклий Кобахидзе заявил на брифинге, что правительство страны «изучает ситуацию» в связи с запретом на импорт в РФ продукции грузинских винодельческих компаний и «надеется на изменение подхода». «Мы работаем над этим»,— сообщил глава правительства, передает «Общественный вещатель Грузии».	https://www.kommersant.ru/doc/9024733	\N	2026-10-12 05:20:38+00	93
1	Совбез РФ заявил об угрозе от появления военной инфраструктуры США в Афганистане	Возможное появление военной инфраструктуры США в Афганистане будет представлять угрозу для всех стран региона, утверждает замсекретаря Совета безопасности России Александр Венедиктов. Он уверяет, что диалог России с Афганистаном в области безопасности предполагает в том числе недопущение возобновления присутствия «внерегиональных государств».	https://www.kommersant.ru/doc/9024721	\N	2026-10-12 05:04:07+00	94
1	К главе Новороссийска Кравченко пришли с обыском	Следственные действия проходят в кабинете главы администрации Новороссийска Андрея Кравченко, сообщил источник «Ъ» в правоохранительных органах. По данным РЕН ТВ, оттуда изымают документы, представляющие интерес для следствия.	https://www.kommersant.ru/doc/9024729	\N	2026-10-12 04:58:52+00	95
1	«Почта России» увеличит выручку за счет повышенной комиссии за доставку пенсий	Комиссия за доставку пенсий и других социальных выплат «Почтой России» увеличится до 1,5% в 2027 году, заявил глава Минцифры России Максут Шадаев. По его словам, это поможет избежать убыточности компании и получить дополнительные средства на ее развитие.	https://www.kommersant.ru/doc/9024657	\N	2026-10-12 04:46:36+00	96
1	Германия призвала Евросоюз готовить здравоохранение к военным кризисам	Министр здравоохранения Германии Карстен Линнеманн призвал страны Евросоюза заранее укреплять и адаптировать системы здравоохранения к возможным кризисам, связанным с военными действиями. Об этом он заявил на Всемирной конференции здравоохранения в Берлине, передает Rapporteur.	https://www.kommersant.ru/doc/9024712	\N	2026-10-12 04:43:16+00	97
1	ЕС включил в санкционный список автопроизводителя «ГАЗ»	Евросоюз (ЕС) внес в 22-й пакет санкций российского производителя грузовиков и автобусов ПАО «ГАЗ». По версии ЕС, компания причастна к российскому военно-промышленному комплексу, что позволяет ей получать субсидии для покрытия расходов на жилье для сотрудников.	https://www.kommersant.ru/doc/9024697	\N	2026-10-12 04:33:31+00	98
1	Песков: Путин и Алиев не обсуждали в Туркмении тему задержанных в Баку россиян	Президенты России и Азербайджана Владимир Путин и Ильхам Алиев во время переговоров в Туркмении не касались темы задержания россиян в Баку в 2025 году. Об этом сообщил пресс-секретарь российского президента Дмитрий Песков.	https://www.kommersant.ru/doc/9024700	\N	2026-10-12 04:29:51+00	99
1	Глава «Ижавиа» Набиев возглавил АО «Аэропорт Ижевска»	Руководитель авиакомпании «Ижавиа» Руслан Набиев назначен генеральным директором АО «Аэропорт Ижевска». Соответствующая запись внесена в Единый государственный реестр юридических лиц (ЕГРЮЛ) 9 октября, на изменение обратил внимание «Интерфакс».	https://www.kommersant.ru/doc/9024587	\N	2026-10-12 04:19:27+00	100
1	Мэр Кишинева призвал отказаться от производства дронов	Мэр Кишинева Ион Чебан призвал депутатов парламента Молдавии отказаться от поправок, которые позволят производить в стране беспилотники. По его мнению, такие предприятия могут превратить республику в военную цель и поставить под угрозу безопасность граждан.	https://www.kommersant.ru/doc/9024689	\N	2026-10-12 04:18:16+00	101
1	Сотрудники Министерства обороны Германии обвинили руководство в кумовстве	Сотрудники Министерства обороны ФРГ «очень обеспокоены и недовольны» кадровой политикой его главы Бориса Писториуса. Они утверждают, что при распределении ключевых постов, оценке работы и продвижении по службе больше ценятся личные и партийные связи, чем реальная квалификация и профессиональный опыт.	https://www.kommersant.ru/doc/9024658	\N	2026-10-12 04:18:11+00	102
1	Песков: Россия не ищет раскола между США и Европой из-за Украины	Российские власти ищут решения, которые позволят выйти на мирное урегулирование по Украине, утверждает пресс-секретарь президента Дмитрий Песков. В Кремле положительно оценили усилия переговорщиков США.	https://www.kommersant.ru/doc/9024680	\N	2026-10-12 04:16:21+00	103
1	Brent превысила $106 за баррель впервые с конца сентября	Декабрьский фьючерс на нефть марки Brent на торгах в 14:09 мск поднялся на 1,35% -- до $106,13 за баррель. В последний раз Brent торговалась выше $106 за баррель 29 сентября 2026 года.	https://www.kommersant.ru/doc/9024686	\N	2026-10-12 04:15:40+00	104
1	На Соловках произошел разлив 700 л дизеля из-за повреждения трубопровода	Прокуратура Архангельской области и Ненецкого автономного округа начала проверку по факту разлива дизельного топлива на Соловецком архипелаге. 11 октября подрядчик при земляных работах, предварительно, пробил топливопровод в поселке Соловецкий.	https://www.kommersant.ru/doc/9024673	\N	2026-10-12 04:06:08+00	105
1	Даниил Медведев вышел в четвертый круг «мастерса» в Шанхае	Шестая ракетка мира Даниил Медведев пробился в четвертый круг турнира Ассоциации теннисистов-профессионалов (ATP) серии Masters в Шанхае. В третьем раунде россиянин обыграл чеха Далибора Сврчину, занимающего 126-е место в мировом рейтинге.	https://www.kommersant.ru/doc/9024669	\N	2026-10-12 04:03:20+00	106
1	Мосгорсуд признал законным штраф Roblox за пропаганду запрещенной ЛГБТ	Апелляционная инстанция Мосгорсуда оставила в силе штраф, назначенный игровой платформе Roblox. Его присудили за пропаганду движения ЛГБТ (признано экстремистским и запрещено в России), сообщила пресс-служба столичных судов.	https://www.kommersant.ru/doc/9024668	\N	2026-10-12 04:03:01+00	107
1	Росстандарт запретил продажи некоторых китайских грузовиков // Росстандарт запретил продажи грузовиков Dongfeng, Foton, XCMG и JAC	Росстандарт запретил допуск на российский рынок некоторых моделей грузовиков китайских Dongfeng, Foton, XCMG и JAC. Решение было принято по итогам внеплановых проверок их официальных представителей и заводов, сообщила пресс-служба ведомства.	https://www.kommersant.ru/doc/9024653	\N	2026-10-12 03:57:06+00	108
1	Путин встретился с председателем «Деловой России» Репиком	Президент России Владимир Путин провел в Кремле переговоры с председателем «Деловой России» Алексеем Репиком. Во время встречи в Кремле глава государства затронул тему инвестиционного климата, а также обратил внимание господина Репика на условия, при которых бизнес будет чувствовать себя уверенно и в безопасности.	https://www.kommersant.ru/doc/9024659	\N	2026-10-12 03:55:46+00	109
1	В новый пакет санкций ЕС внесли «Газовые турбины» и руководство предприятий ОПК	Евросоюз (ЕС) включил в 22-й пакет антироссийских санкций производителя газотурбинного оборудования «ОДК — Газовые турбины». Ограничения также затронули гендиректора научно-исследовательского института точных приборов «Роскосмоса» и главу 81-го бронетанкового ремонтного завода.	https://www.kommersant.ru/doc/9024641	\N	2026-10-12 03:47:52+00	110
1	Песков: Путин готов объявить перемирие в день выборов на Украине	Президент России Владимир Путин будет готов дать указание о прекращении ударов по Украине в день выборов, если те состоятся. Об этом заявил его пресс-секретарь Дмитрий Песков.	https://www.kommersant.ru/doc/9024651	\N	2026-10-12 03:46:21+00	111
1	Криштиану Роналду назвал себя лучшим футболистом в истории	Португальский нападающий Криштиану Роналду заявил в интервью CNN Portgual, что считает себя величайшим игроком в истории футбола. По его словам, он не видел «никого лучше себя».	https://www.kommersant.ru/doc/9024646	\N	2026-10-12 03:42:59+00	112
1	Евросоюз ввел санкции против «Самолета» и его гендиректора Анны Акиньшиной	Российский застройщик «Самолет» и его гендиректор Анна Акиньшина пополнили новый санкционный список Евросоюза, указано в постановлении Совета ЕС. Из документа следует, что госпожа Акиньшина «отвечает за управление и деятельность компании», которая нанимала рабочих из КНДР.	https://www.kommersant.ru/doc/9024636	\N	2026-10-12 03:34:57+00	113
1	В ЦБ назвали условие для снижения ставки в 2027 году	Важным условием для снижения ключевой ставки в 2027 году является планируемое понижение структурного первичного дефицита бюджета, заявил зампред Центробанка (ЦБ) Алексей Заботкин. Он назвал бюджет «очень важным источником спроса в экономике».	https://www.kommersant.ru/doc/9024590	\N	2026-10-12 03:28:58+00	114
1	На спутники связи и вещания «Экспресс» выделят 53,6 млрд рублей до 2029 года	Государство планирует выделить ФГУП «Космическая связь» (ГП КС) 53,6 млрд руб. до 2029 года на создание геостационарных спутников связи и вещания, следует из пояснительной записки к проекту бюджета. В Минцифры “Ъ” рассказали, что сейчас создаются восемь новых спутников серии «Экспресс»: ввод в эксплуатацию трех аппаратов планируется на 2029 год и еще пяти — в 2030 году.	https://www.kommersant.ru/doc/9024629	\N	2026-10-12 03:28:23+00	115
2	«Красцветмет» предложил упростить покупку мелких слитков для физлиц	Компания «Красцветмет» (крупный производитель слитков драгметаллов и ювелирных изделий) предлагает либерализовать розничный рынок золота и серебра, разрешив продажу слитков золота массой до 20 г и серебра массой до 250 г физлицам без верификации покупателя. Об этом заявил гендиректор компании Михаил Дягилев.	https://www.vedomosti.ru/business/articles/2026/10/12/1236142-uprostit-pokupku-melkih-slitkov	\N	2026-10-11 14:06:09+00	116
2	Столичные власти ищут операторов еще трех проектов КРТ в Москве	Мэрия Москвы выставила на продажу права на реорганизацию в рамках программы комплексного развития территории (КРТ) 22,79 га в Харьковском проезде в Западном Бирюлеве. Соответствующее уведомление опубликовано на столичном инвестиционном портале. Из имеющихся там документов следует, что на этой площадке можно будет построить почти 442 000 кв. м недвижимости, из которых 201 805 кв. м придется на жилье, а остальное – на коммерческие объекты. Аукцион должен состояться в середине ноября.	https://www.vedomosti.ru/realty/articles/2026/10/12/1236141-vlasti-ischut-operatorov-proektov-krt	\N	2026-10-11 14:05:47+00	117
2	В России растет число производителей готовой еды	На 1 октября в России насчитывалось 2710 производителей готовой еды, подсчитал сервис «Контур. Фокус». По его данным, это на 10% больше, чем было в аналогичный период прошлого года. Данная категория показала самый высокий рост в сегменте пищевой промышленности, уточняет представитель этой компании.  Для сравнения, число производителей какао, шоколада и сахаристых изделий увеличилось на 7,9% до 2737, сухарей, печенья и тортов длительного хранения – на 7,1% до 3637, хлеба и мучных кондитерских изделий – на 5,9% до 22 381, кормов для домашних животных – на 4,6% до 1014. При этом в отдельных отраслях количество игроков почти не изменилось или, наоборот, снизилось. Например, производителей кормов для сельхозживотных за год стало лишь на 0,3% больше (до 1722 компаний), а организаций, занимающихся мукомольной и крупяной продукцией, на 4% меньше (до 2192).	https://www.vedomosti.ru/business/articles/2026/10/12/1236137-chislo-proizvoditelei-gotovoi-edi	\N	2026-10-11 14:05:21+00	118
2	ИИ стал чаще атаковать сайты российских компаний	В III квартале 2026 г. количество попыток вторжений с использованием искусственного интеллекта (ИИ) выросло примерно в 5 раз относительно II квартала 2026 г. и достигло 1,7 млн. В результате доля атак с использованием ИИ в общем объеме угроз выросла с 1,1 до 5,6%. Такие данные содержатся в исследовании Positive Technologies, с которым ознакомились «Ведомости».	https://www.vedomosti.ru/technology/articles/2026/10/12/1236131-ii-stal-chasche-atakovat	\N	2026-10-11 14:05:03+00	119
2	Атаки на дата-центры могут усилить давление на акции «Яндекса»	После начала атак БПЛА на дата-центры «Яндекса» 8 и 9 октября акции компании упали на 7,67%, сейчас они торгуются на уровне 3411 руб. С начала года акции потеряли 25,3%. В то же время, согласно данным Мосбиржи, дневной объем торгов акциями «Яндекса» в пятницу, 9 октября, достиг 13 млрд руб. – максимума с конца июля 2024 г.	https://www.vedomosti.ru/investments/articles/2026/10/12/1236136-davlenie-na-aktsii-yandeksa	\N	2026-10-11 14:04:17+00	120
2	Начнет ли Саудовская Аравия вторжение в Йемен после атаки на Эр-Рияд	Саудовское руководство с 11 октября на неопределенное время приостановило работу международного аэропорта им. короля Халида в Эр-Рияде сразу после самой смертоносной воздушной атаки по объекту с начала ближневосточного кризиса в начале года. Как передают Associated Press и The Wall Street Journal, во время ракетного обстрела ракеты попали в третий и четвертый терминалы, из-за чего аэропорт получил серьезные повреждения, а часть крыши обрушилась на находящихся внутри людей. В результате погибло 12 человек, еще 309 гражданских получили ранения разной степени тяжести, сообщает главное управление гражданской авиации королевства (GACA). Помимо саудовских жителей среди погибших оказались еще граждане США, Бангладеш, Палестины, Египта, Иордании, Сирии и Судана.	https://www.vedomosti.ru/politics/articles/2026/10/12/1236133-nachnet-li-saudovskaya-araviya-vtorzhenie	\N	2026-10-11 14:03:47+00	121
2	Чем известен Звинчук, которого задержали, а затем выслали власти Черногории	Буквально за три дня завершилась история с задержанием в Черногории руководителя Telegram-проекта «Рыбарь» Михаила Звинчука с женой Валерией и еще двумя россиянами. «Успешную операцию» 9 октября подтвердил черногорский премьер Милойко Спаич в Х, заявив, что Подгорица «предупреждала, что попытки гибридного воздействия и дестабилизации Черногории неотступно сопровождают наш европейский путь».	https://www.vedomosti.ru/politics/articles/2026/10/12/1236123-chem-izvesten-zvinchuk	\N	2026-10-11 14:03:29+00	122
2	Что означают протесты в Индии	В Индии 10 октября многодневные протесты оппозиции достигли кульминации и, по сообщению газеты Hindu, в ходе их проведения было задержано более 5000 человек. Митинги и шествия организованы недавно возникшим молодежным движением «Партия тараканов» и альянсом INDIA, куда входит старейшая партия страны Индийский национальный конгресс (ИНК) во главе с Рахулом Ганди. На фоне протестов в Нью-Дели было закрыто метро, также оппозиционные акции проходили в крупнейшем городе Индии – Мумбаи. Как пишет Associated Press (AP), в столице полиция активно задерживала протестующих и искала демонстрантов в транспорте, также были введены ограничения на работу мобильного интернета. Кроме того, был задержан лидер «Партии тараканов» Абхиджит Дипке, полиция арестовала его в аэропорту Нью-Дели. Представитель правящей партии «Бхаратия джаната парти» (БДП; Индийская народная партия) премьер-министра страны Нарендры Моди Самбит Патра назвал протестующих «анархическими элементами» и заявил о «полном разгроме их демонстрационного шоу».	https://www.vedomosti.ru/politics/articles/2026/10/12/1236121-protesti-v-indii	\N	2026-10-11 14:02:53+00	123
2	Алиментный баланс	В Конституционном суде состоялось слушание по жалобе вратаря сборной России и французского «Пари Сен-Жермен» Матвея Сафонова о проверке конституционности п. 1 ст. 81 Семейного кодекса, который устанавливает размер алиментов на одного ребенка в размере одной четверти дохода родителя.	https://www.vedomosti.ru/opinion/columns/2026/10/12/1236134-alimentnii-balans	\N	2026-10-11 14:02:32+00	124
2	Этюд оптимизма	Завершая процесс замещения индивидуального логического сознания человека компьютерным, ИИ лишает человеческое логическое сознание ценности, а значит, в перспективе и отменяет его, оставляя человеку лишь внелогическое – творческое сознание «через озарения». Уже сейчас, используя ИИ, пользователь в принципе не может понимать, как получено то или иное решение.	https://www.vedomosti.ru/opinion/columns/2026/10/12/1236129-etyud-optimizma	\N	2026-10-11 14:02:15+00	125
2	Чем владеет царь-инвестор	Председатель правления Сбербанка Герман Греф объявил розничного инвестора «нашим царем». Иронично, что царем покупателя называет продавец, прямо классика ритейла: «Клиент всегда прав». Мне же хочется процитировать строчки из известной композиции «Наутилуса»: «Корона твоя из клена». Попробую разобраться, что же за царство у этого царя.	https://www.vedomosti.ru/opinion/columns/2026/10/12/1236128-chem-vladeet-tsar-investor	\N	2026-10-11 14:02:00+00	126
2	Итоги торгов на Мосбирже с 5 по 9 октября	Главный бенчмарк российского фондового рынка за неделю с 5 по 9 октября вырос на 1,94% до 2321,31 пункта. Его долларовый аналог индекс РТС увеличился на 0,23% до 861,28 пункта.	https://www.vedomosti.ru/investments/articles/2026/10/11/1236120-itogi-torgov-na-mosbirzhe	\N	2026-10-11 10:30:11+00	127
2	Как мировые СМИ отреагировали на заочный конфликт Трампа и Зеленского	Телефонный разговор президентов России и США Владимира Путина и Дональда Трампа 9 октября и последовавшая за ним сделка по поставкам российского дизельного топлива на американский и мировой рынки стали переломным моментом в отношениях Киева и Вашингтона. Решение, о котором украинская делегация узнала в ходе переговоров в Майами, вызвало резкую реакцию президента Украины Владимира Зеленского.	https://www.vedomosti.ru/politics/articles/2026/10/11/1236086-kak-mirovie	\N	2026-10-11 05:22:18+00	128
2	Какие сервисы работают с перебоями после атаки на дата-центр во Владимире	11 октября дата-центр российского «Яндекса» подвергся атаке украинских дронов во Владимире. Пострадавших нет, но сама инфраструктура объекта была повреждена, корпорация объявила об полной остановке работы серверной. Объект «Яндекса» во Владимире стал третьим за последнюю неделю, подвергшимся атаке БПЛА. Как и в прошлых случаях, ряд российских сервисов столкнулись со сбоями в работе. «Ведомости» собрали главное, что известно о состоянии Рунета на полдень 11 октября.	https://www.vedomosti.ru/politics/articles/2026/10/11/1236078-kakie-servisi	\N	2026-10-11 02:50:51+00	129
2	Что известно о последствиях атак по третьему дата-центру «Яндекса»	В ночь на 11 октября украинские беспилотники атаковали дата-центр «Яндекса» во Владимире. Yandex Cloud официально подтвердил: инфраструктура объекта повреждена, работа полностью остановлена, пострадавших нет. Это уже третий дата-центр «Яндекса», пострадавший за последние несколько дней.	https://www.vedomosti.ru/society/articles/2026/10/11/1236064-chto-izvestno-posledstviyah	\N	2026-10-10 22:58:37+00	130
2	И все-все-все: как Винни-Пух стал бременем для своих создателей	14 октября 1926 г. английский драматург Алан Александр Милн опубликовал книгу о Винни-Пухе, Кристофере Робине и других обитателях Стоакрового леса. История, персонажей которой автор срисовал со своего сына и его игрушек, мгновенно стала бестселлером, но привела к семейной драме. Как сказка о Винни-Пухе погубила славу серьезного писателя и разрушила жизнь настоящего мальчика – в материале «Ведомостей».	https://www.vedomosti.ru/society/articles/2026/10/11/1235811-i-vse-vse-vse	\N	2026-10-10 21:56:45+00	131
2	Стахановцы войны: как советские снайперы соревновались в убитых немцах	Осенью 1941 г. на Ленинградском фронте, где ценой невероятных усилий вермахт был остановлен на подступах к Северной столице, появилось так называемое снайперское движение. По аналогии со стахановским, оно предполагало перевыполнение плана, но не в забое и не у доменной печи, а прямо на передовой. Абсолютным лидером соревнования стал Михаил Сурков, на счету которого 702 убитых немца. О феномене движения и других его главных героях – в материале «Ведомостей».	https://www.vedomosti.ru/society/articles/2026/10/11/1233214-stahanovtsi-voini-kak-sovetskie	\N	2026-10-10 21:56:17+00	132
2	Кабмин частично снял запрет на экспорт дизельного топлива из России	Правительство России частично сняло запрет на экспорт дизельного топлива. Решение вступает в силу 10 октября и позволит на первом этапе направить на мировой рынок 500 000 т топлива, сообщили в кабмине.	https://www.vedomosti.ru/business/news/2026/10/10/1236040-chastichno-snyal-zapret	\N	2026-10-10 11:32:02+00	133
2	Как мировые СМИ оценили сделку по дизелю между Россией и США	Президенты России и США Владимир Путин и Дональд Трамп договорились о поставках российского дизельного топлива на американский и мировой рынки. Американская сторона выдала временную лицензию, отменяющую санкционные ограничения на российский дизель, а Россия начала снимать ограничения на его экспорт. Трамп сообщил, что по результатам переговоров стороны условились о немедленной поставке свыше 300 000 т дизтоплива в США и на мировой рынок. В ноябре планируется отгрузить еще 500 000 т, а следом – 1 млн т. В зависимости от состояния российских НПЗ Россия в короткие сроки дополнительно поставит 3 млн т.	https://www.vedomosti.ru/politics/articles/2026/10/10/1235994-otsenili-sdelku-dizelyu	\N	2026-10-10 01:37:24+00	134
2	Шварценеггер утопил робота в металле: новости, которые вы могли пропустить	На этой неделе стало известно, что американец годами торговал по почте плутонием, который покупал в России, воры украли одну из самых тяжелых и дорогих книг мира, иллюстрированную Сальвадором Дали, Арнольд Шварценеггер убил робота, Claude пишет доносы на своих пользователей, становится понятным, каким будет такси будущего.	https://www.vedomosti.ru/technology/articles/2026/10/10/1235825-shvartsenegger-utopil	\N	2026-10-09 22:53:37+00	135
2	В мечтах о Марсе: Гарри Попов и его электрические ракетные двигатели	3 октября в возрасте 90 лет умер академик Гарри Попов, руководивший созданием электрических ракетных двигателей (ЭРД). Этими силовыми установками оснащены Международная космическая станция (МКС) и современные спутники, а в будущем с их помощью человечество будет летать на Марс. Что выдающийся ученый рассказывал о технологии, которой посвятил всю жизнь, – в материале «Ведомостей».	https://www.vedomosti.ru/technology/articles/2026/10/10/1235050-garri-popov	\N	2026-10-09 21:27:55+00	136
2	Алгоритмы прогресса: как ИИ закрывает пробелы в науке и истории	В начале октября стало известно, что искусственный интеллект (ИИ) расшифровал письмо, посланное от имени Наполеона Бонапарта одному из французских генералов. Историки и филологи бились над ключом к шифру более 200 лет, нейросеть нашла его за шесть часов. «Ведомости» собрали самые яркие примеры того, как ИИ находил ответы на загадки многовековой давности или за считанные часы проделывал работу, на которую у ученых ушли бы десятки лет.	https://www.vedomosti.ru/technology/articles/2026/10/10/1235408-algoritmi-progressa	\N	2026-10-09 21:25:08+00	137
2	Дизель в обмен на снятие санкций: о чем договорились РФ и США	Президент США Дональд Трамп сообщил в Truth Social о телефонном разговоре с президентом России Владимиром Путиным. Стороны договорились о поставках российского дизельного топлива на американский и мировой рынки. США выдали временную лицензию, снимающую санкции с российского дизеля. Россия начала снимать ограничения на экспорт. На этом фоне индекс Мосбиржи вырос. «Ведомости» собрали главное о договоренностях стран.	https://www.vedomosti.ru/business/articles/2026/10/09/1235972-o-dogovorennostyah-rossii-i-ssha	\N	2026-10-09 13:43:06+00	138
2	Путин подтвердил готовность поставлять нефть и нефтепродукты на мировой рынок	Президент России Владимир Путин в ходе телефонного разговора с президентом США Дональдом Трампом подтвердил готовность России поставлять нефть и нефтепродукты на американский и мировой рынки. Об этом говорится в заявлении президента, опубликованном на сайте Кремля.	https://www.vedomosti.ru/politics/articles/2026/10/09/1235970-putin-podtverdil-gotovnost	\N	2026-10-09 13:05:42+00	139
2	Принудительное лицензирование лекарств в РФ отличается от мировой практики	В мировой практике принудительное лицензирование в основном применяется в отношении противовирусных и противоопухолевых лекарств, тогда как в России этот механизм распространяется еще и на препараты для терапии сахарного диабета и муковисцидоза. К таким выводам пришли Санкт-Петербургский государственный химико-фармацевтический университет (СПХФУ) и ассоциация фармацевтических компаний «Инфарма», проанализировавшие международную практику принудительного лицензирования и государственного использования патентов на лекарства за 1995–2025 гг. С исследованием ознакомились «Ведомости».	https://www.vedomosti.ru/society/articles/2026/10/09/1235912-prinuditelnoe-litsenzirovanie-lekarstv	\N	2026-10-09 09:14:07+00	140
2	Минсельхоз установил цены для закупки пшеницы в госфонд	Минсельхоз РФ подготовил проект приказа, устанавливающий предельные уровни минимальных цен на зерно для проведения государственных закупочных интервенций, сообщили два источника «Ведомостей» на зерновом рынке. По их данным, проект уже согласован с ФАС России, в ближайшее время ожидается его регистрация в Минюсте.	https://www.vedomosti.ru/business/articles/2026/10/09/1235868-tseni-dlya-zakupki-pshenitsi	\N	2026-10-09 07:04:02+00	141
2	Что известно о задержании руководителя «Рыбаря» Михаила Звинчука в Черногории	Руководитель российского Telegram-проекта «Рыбарь» Михаил Звинчук задержан в Черногории вместе с несколькими сортаниками. Информацию о задержании первоначально распространило местное издание Vijesti со ссылкой на источники в структурах безопасности страны. Позднее ее подтвердили представители самого проекта.  «Ведомости» собрали всю информацию о задержании Звинчука.	https://www.vedomosti.ru/politics/news/2026/10/09/1235752-chto-izvestno	\N	2026-10-09 02:57:10+00	142
2	ФОМ и ВЦИОМ отметили рост доверия россиян к Путину	Деятельность президента России Владимира Путина положительно оценивают 73% россиян. Об этом свидетельствуют данные социологического опроса Фонда общественного мнения (ФОМ), проведенного со 2 по 4 октября. Показатель вырос на 1 процентный пункт (п. п.) по сравнению с прошлыми данными (25–27 сентября).	https://www.vedomosti.ru/politics/articles/2026/10/09/1235702-rost-doveriya-k-putinu	\N	2026-10-09 02:02:02+00	143
2	Что известно об атаках дронов на дата-центры «Яндекса»	В ночь на 9 октября украинские беспилотники атаковали дата-центр «Яндекса» в Калуге. Несколько модулей выведены из строя, часть сервисов работает с перебоями. Ранее, 8 октября, аналогичной атаке подвергся дата-центр в Сасово Рязанской области, что вызвало массовые сбои российских сайтов и приложений. «Ведомости» собрали главное о происшествиях.	https://www.vedomosti.ru/politics/articles/2026/10/09/1235705-ob-atakah-na-data-tsentri	\N	2026-10-09 01:35:08+00	144
2	Главное из выступления Путина на саммите СНГ	Президент России Владимир Путин 9 октября принял участие в саммите СНГ в Туркменбаши. Глава государства прибыл в Туркмению с двухдневным рабочим визитом 8 октября. На заседании Совета глав государств СНГ Путин говорил о торговле внутри Содружества и дальнейшем экономическом сотрудничестве, сохранении общей исторической памяти, а также пригласил лидеров стран объединения на традиционную встречу в Санкт-Петербурге. «Ведомости» собрали главное.	https://www.vedomosti.ru/politics/articles/2026/10/09/1235693-glavnoe-iz-vistupleniya	\N	2026-10-09 01:16:33+00	145
2	Что известно о последствиях ночных атак на российские регионы	ВСУ ночью предприняли массированную беспилотную атаку на регионы России. По данным Минобороны РФ, силы ПВО сбили 505 БПЛА самолетного типа. В Тверской области загорелся завод, а в Калужской при налете БПЛА пострадали девять человек. Что известно об атаках на российские регионы к этому часу – в материале «Ведомостей».	https://www.vedomosti.ru/politics/news/2026/10/09/1235665-chto-izvestno-atakah	\N	2026-10-09 00:23:51+00	146
2	Утренний звон по рынку акций 9 октября	Российский рынок акций в пятницу утром умеренно растет. По состоянию на 09:15 мск индекс Мосбиржи вырос по отношению к закрытию предыдущего дня на 0,19% и составил 2316,78. Индекс РТС вырос на 0,19% и составил 854,44.	https://www.vedomosti.ru/investments/articles/2026/10/09/1235659-utrennii-zvon	\N	2026-10-08 23:38:21+00	147
2	Где на думских выборах «Единая Россия» максимально улучшила результат	Наиболее сильный прирост голосов (свыше 20 п. п.) за «Единую Россию» (ЕР) на думских выборах в девятый созыв по сравнению с результатами 2021 г. зафиксирован в Амурской, Ивановской, Курганской, Оренбургской, Сахалинской, Смоленской областях, на Камчатке, в Приморском и Хабаровском краях, подсчитали «Ведомости». На Сахалине ЕР набрала на 25,28 п. п. больше, чем пять лет назад (61,01%), в Амурской области – на 25,77 п. п. (60,09%), в Смоленской – на 25,7 п. п. (65,25%).	https://www.vedomosti.ru/politics/articles/2026/10/09/1235611-gde-edinaya-rossiya-uluchshila-rezultat	\N	2026-10-08 14:16:51+00	148
2	Как связан массовый сбой в рунете с атакой ВСУ на дата-центр «Яндекса»	Российские сайты и приложения 8 октября столкнулись с массовыми перебоями: пользователи не могли открыть ресурсы СМИ, транспортных компаний и онлайн-сервисов.	https://www.vedomosti.ru/technology/articles/2026/10/09/1235618-kak-svyazan-massovii-sboi-v-runete-s-atakoi-vsu	\N	2026-10-08 14:16:06+00	149
2	Конституционный суд может уточнить порядок взыскания алиментов	Конституционный суд (КС) провел открытое заседание по жалобе вратаря сборной России и французского «Пари Сен-Жермен» Матвея Сафонова. Футболист оспорил положения Семейного кодекса (СК). По его мнению, установленная законом выплата алиментов в виде четвертой доли от его заработка несоразмерна реальным потребностям ребенка. Кроме этого отсутствие верхних пределов размера выплаты создает риск злоупотреблений со стороны его бывшей жены, считает спортсмен. Но представители властей в КС почти единогласно не нашли нарушений в оспариваемых нормах (п. 1 ст. 81 СК), как и несоответствия этой нормы Конституции.	https://www.vedomosti.ru/society/articles/2026/10/09/1235617-konstitutsionnii-sud-mozhet-utochnit-poryadok-vziskaniya-alimentov	\N	2026-10-08 14:14:38+00	150
2	Ямпольская назвала преимущества создания единой нейросети для школ	Советник президента РФ Елена Ямпольская поддержала создание единой нейросети в сфере образования. Конечная цель ее внедрения – облегчить деятельность учителей, т. е. освободить их время и ресурсы для живой творческой работы с детьми, заявила она журналистам во время брифинга 8 октября.	https://www.vedomosti.ru/society/articles/2026/10/09/1235615-yampolskaya-nazvala-preimuschestva	\N	2026-10-08 14:14:15+00	151
2	В России предложили запретить продажу вейпов рожденным с 2009 года	В России предложили рассмотреть возможность так называемого поколенческого запрета на продажу отдельных видов никотинсодержащей и альтернативной табачной продукции гражданам. Ограничения должны коснуться всех, кто родился после 1 января 2009 г. (сейчас самым старшим из них около 17 лет). Речь может идти, в частности, о продаже вейпов, электронных сигарет, нюхательного и жевательного табака и табака для кальяна.	https://www.vedomosti.ru/society/articles/2026/10/09/1235610-predlozhili-zapretit-prodazhu-veipov	\N	2026-10-08 14:13:27+00	152
3	Россиянам запретили покупать цифровые права на акции публичных компаний	Россияне смогут приобретать цифровые права на акции, но только непубличных компаний, следует из вступившего в силу Закона «О цифровых правах и цифровых валютах». Также новым законом предусмотрен выпуск долговых цифровых финансовых активов.	https://www.cnews.ru/news/top/2026-10-09_rossiyanam_zapretili_pokupat	\N	2026-10-09 05:50:00+00	206
2	Кого оппозиция отправит в руководство комитетов Госдумы	Первое пленарное заседание Госдумы после региональной недели состоится 13 октября. Скорее всего, на нем будут утверждены заместители и первые заместители председателей комитетов, сообщили четыре собеседника «Ведомостей» в нижней палате. 12 октября соберется совет Госдумы.	https://www.vedomosti.ru/politics/articles/2026/10/09/1235612-kogo-oppozitsiya-otpravit-v-rukovodstvo-komitetov	\N	2026-10-08 14:13:03+00	153
2	Спор мобильных операторов и банков о маркировке получил новый виток развития	Национальный совет финансового рынка (НСФР) 7 октября направил министру цифрового развития Максуту Шадаеву и председателю Банка России Эльвире Набиуллиной письмо с обоснованием незаконности отключения операторами исходящих звонков от банков. Письмо, подписанное председателем НСФР Андреем Емелиным, есть в распоряжении «Ведомостей», его подлинность подписавший подтвердил. По его словам, позиция совета отражает мнение крупнейших банков, МФО, коллекторских агентств, управляющих компаний в сфере ЖКУ (особенно региональных), Ассоциации региональных расчетных центров и др.	https://www.vedomosti.ru/finance/articles/2026/10/09/1235616-spor-mobilnih-operatorov-i-bankov	\N	2026-10-08 14:12:18+00	154
2	ФНС обозначила признаки созданных для налоговой оптимизации ЗПИФов	Экспертный совет при ФНС по крупнейшим налогоплательщикам опубликовал меморандум, в котором закрепил признаки закрытых паевых инвестиционных фондов (ЗПИФ), которые, по мнению ведомства, создаются исключительно для ухода от налогов. Документ был утвержден месяц назад по итогам заседания экспертного совета при участии бизнеса, представителей вузов и налоговых юристов, следует из протокола мероприятия, с которым ознакомились «Ведомости».	https://www.vedomosti.ru/economics/articles/2026/10/09/1235602-fns-oboznachila-priznaki-sozdannih-dlya-nalogovoi-optimizatsii-zpifov	\N	2026-10-08 14:09:56+00	155
2	ЦБ определил правила антиотмывочного контроля для криптодепозитариев	Банк России определил, как новые участники рынка криптовалют – цифровые депозитарии – должны строить антиотмывочный контроль. Проект положения о правилах внутреннего контроля в целях противодействия легализации (отмыванию) доходов, полученных преступным путем, финансированию терроризма и экстремистской деятельности (ПОД/ФТ/ЭД) ЦБ опубликовал для обсуждения.	https://www.vedomosti.ru/finance/articles/2026/10/09/1235599-tsb-opredelil-pravila-antiotmivochnogo-kontrolya	\N	2026-10-08 14:09:25+00	156
2	Россияне снизили ожидания по зарплатам впервые за восемь лет	Впервые за долгое время в России зафиксировано снижение уровня желаемых зарплат, говорится в исследовании Финансового университета при правительстве, с которым ознакомились «Ведомости». За весь период проведения наблюдений с 2018 г. показатели в первый раз перешли к снижению, сообщает руководитель проекта, заместитель научного руководителя Финансового университета Александр Шатилов. В 2026 г. среднее значение желаемой зарплаты россиян на конец III квартала  составляло 151 000 руб. (-1,95% к значениям прошлого года), ее медианное значение – 114 000 руб. в месяц (-4,2%).	https://www.vedomosti.ru/economics/articles/2026/10/09/1235595-rossiyane-snizili-ozhidaniya-po-zarplatam	\N	2026-10-08 14:09:02+00	157
2	Девелоперы до 2030 года могут запустить в Москве жилые проекты на 13 млн кв. м	Застройщики жилья старой Москвы могут до 2030 г. вывести на рынок 234 земельных участка суммарной площадью 1466 га, говорится в исследовании консалтинговой компании Ricci. Общий потенциал этих территорий она оценивает в 13,1 млн кв. м, что лишь немного превышает текущие показатели по уже начатым объектам (12,4 млн кв. м), отмечает ее директор департамента аналитики и исследований рынка Олеся Дзюба.	https://www.vedomosti.ru/realty/articles/2026/10/09/1235609-developeri-mogut-zapustit	\N	2026-10-08 14:06:39+00	158
2	У торгового центра «Сказка» в новой Москве вновь сменился собственник	Закрытый паевой инвестиционный комбинированный фонд (ЗПИФК) «Инвестпроф» выкупил у девелопера «Центр-инвест» торговый центр «Сказка» (40 988 кв. м), расположенный на ул. Корнея Чуковского в Рассказовке в новой Москве. По данным сервиса Asseto, сделка была закрыта 6 октября.	https://www.vedomosti.ru/realty/articles/2026/10/09/1235608-u-torgovogo-tsentra-skazka-vnov-smenilsya-sobstvennik	\N	2026-10-08 14:06:05+00	159
2	Аналитики ожидают роста погрузки на сети РЖД в 2027 году	Погрузка на сети РЖД в 2027 г. составит 1,12–1,16 млрд т в зависимости от сценария, что эквивалентно росту на 0,5–3,7% по сравнению с фактическим результатом 2025 г. Об этом говорится в аналитическом отчете Rollingstock Agency (RSA), который есть у «Ведомостей».	https://www.vedomosti.ru/business/articles/2026/10/09/1235604-analitiki-ozhidayut-rosta-pogruzki	\N	2026-10-08 14:05:37+00	160
2	Сбербанк впервые с 2015 года секьюритизирует автокредиты	В конце ноября – начале декабря 2026 г. может состояться первая пилотная секьюритизация автокредитов Сбербанка – банк объединит выданные ссуды в единый пул и выпустит под их обеспечение облигации для продажи инвесторам. Выпуск анонсировал первый зампред правления банка Кирилл Царев на форуме «Настоящее будущее».	https://www.vedomosti.ru/investments/articles/2026/10/09/1235600-sberbank-sekyuritiziruet-avtokrediti	\N	2026-10-08 14:04:57+00	161
2	Евросоюз и Китай подошли к острой точке в торговле	Еврокомиссар по торговле и экономической безопасности Марош Шефчович 8 и 9 октября в Пекине проводит переговоры с министром коммерции КНР Ван Вэньтао в новом формате. В июне 2026 г. стороны, создав новую платформу для консультаций по вопросам торговли и инвестиций, договорились выбрать октябрь ориентиром для подведения их промежуточных итогов. Канал Euronews считает, что в ходе нынешнего визита еврокомиссара ставки будут «высоки, как никогда», а гонконгская газета SCMP видит сейчас «последний шанс» для получения доказательств результативности диалога. Но, судя по всему, урегулировать приемлемым способом основные разногласия по торговле у Евросоюза (ЕС) и Китая не получается.	https://www.vedomosti.ru/economics/articles/2026/10/09/1235596-evrosoyuz-kitai-podoshli-k-ostroi-tochke-v-torgovle	\N	2026-10-08 14:04:32+00	162
2	Смогут ли Армения и РЖД договориться по армянским железным дорогам	Премьер-министр Армении Никол Пашинян намерен в ближайшее время обсудить с председателем правления ОАО «РЖД» Олегом Белозеровым вопросы, связанные с восстановлением некоторых трансграничных участков железной дороги на армянской территории. Об этом на брифинге перед местными журналистами заявил 8 октября армянский премьер. С 2008 г. вся армянская железнодорожная инфраструктура находится в управлении ЗАО «Южно-Кавказская железная дорога» (ЮКЖД; по договору до 2038 г.) – 100%-ной «дочки» РЖД.	https://www.vedomosti.ru/politics/articles/2026/10/09/1235594-smogut-li-armeniya-i-rzhd-dogovoritsya	\N	2026-10-08 14:03:59+00	163
2	«Магда»: ужас из бункера	Новый сезон театр «Шалом» открыл жесточайшим триллером Майкла Ардитти в блистательном переводе Ольги Варшавер и Татьяны Тульчинской. В основе подробный рассказ, что могло происходить в бункере Гитлера в 1945 г., когда судьба Третьего рейха была уже решена. Густой страшный текст режиссер Евгений Корняг существенно разрядил, жанр обозначил как «колыбельную, переходящую в хоррор» и добавил в сценическое повествование человекообразных кукол в натуральную величину. Будучи главным режиссером Белорусского государственного театра кукол, он умело пользуется их абсолютной выразительностью и чистотой жеста. И не просто так куклы в его спектакле выглядят человечнее и живее людей.	https://www.vedomosti.ru/opinion/columns/2026/10/09/1235584-magda-uzhas-iz-bunkera	\N	2026-10-08 14:02:50+00	164
2	«Битва моторов»: «Руссо-Балт» vs. Benz	В прокат вышло производственно-приключенческое кино о гонках на первом русском автомобиле с Юрой Борисовым и Иваном Янковским в главных ролях. Избегая резких движений и крутых поворотов, режиссер демонстрирует отменные навыки аккуратного вождения, что не очень-то соответствует тематике его фильма	https://www.vedomosti.ru/opinion/columns/2026/10/09/1235583-bitva-motorov-russo-balt-vs-benz	\N	2026-10-08 14:02:28+00	165
2	Павел Лунгин: «Мы все в каком-то смысле свидетели Мамонова»	У Павла Лунгина одна из самых удивительных фильмографий в нашем кино. Трудно поверить, что «Такси-блюз», «Остров» или, к примеру, «Братство» снял один и тот же режиссер. Лунгин интересовался чуть ли не всеми жанрами – фэнтези, триллером, исторической драмой. А теперь пришел и в документальное кино – 22 октября в прокат выходит его двухчасовая биография «Четыре жизни Петра Мамонова», по-настоящему рок-н-ролльный байопик невероятного человека.	https://www.vedomosti.ru/lifestyle/characters/2026/10/09/1235582-mi-vse-svideteli-mamonova	\N	2026-10-08 14:01:45+00	166
2	Итоги торгов на Мосбирже 8 октября	Главный бенчмарк российского фондового рынка по итогам основной сессии в четверг, 8 октября, снизился на 1,07% до 2312,35 пункта. Его долларовый аналог индекс РТС снизился на 1% и составил 852,8 пункта.	https://www.vedomosti.ru/investments/articles/2026/10/08/1235601-itogi-torgov	\N	2026-10-08 11:26:38+00	167
2	Как США используют энергокабели для сохранения гегемонии	США направят максимальную дипломатическую поддержку сооружению подводного силового кабеля в Средиземном море Great Sea Interconnector (GSI), протяженность которого составляет 1208 км и который свяжет Грецию, Кипр и Израиль. Об этом госсекретарь Марко Рубио заявил в ходе своего официального визита в Грецию, который завершился 8 октября.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235569-kak-ssha-ispolzuyut	\N	2026-10-08 09:14:16+00	168
2	Книжные магазины и сервисы сняли с продажи книги Юваля Ноя Харари	На крупнейшем в России книжном сервисе «Литрес» недоступны практически все книги израильского популяризатора науки и футуролога Юваля Ноя Харари, обратил внимание корреспондент «Ведомостей». Купить или прочитать в подписке можно только саммари (краткое содержание) его исследования «Nexus. Краткая история информационных сетей от каменного века до искусственного интеллекта».	https://www.vedomosti.ru/media/articles/2026/10/08/1235563-knizhnie-magazini	\N	2026-10-08 08:47:30+00	169
2	Ямпольская назвала ИИ в образовании дополнительным точильным камнем	Советник президента России Елена Ямпольская поддержала создание единой нейросети в сфере образования. Конечная цель ее внедрения – облегчить деятельность учителям, т. е. освободить их время и ресурсы для живой творческой работы с детьми, заявила она журналистам во время брифинга 8 октября.	https://www.vedomosti.ru/society/articles/2026/10/08/1235519-yampolskaya-nazvala	\N	2026-10-08 07:39:19+00	170
2	В ЦБ призвали не считать криптовалюту «золотым билетом» для инвестиций	Криптовалюту не стоит рассматривать как панацею или «золотой билет» для инвестиций, сказал первый заместитель председателя Банка России Владимир Чистюхин в ходе инвестиционного форума «Настоящее будущее», передает корреспондент «Ведомостей». Криптовалюта – высокорискованный и ненадежный финансовый инструмент, с которым можно работать только при понимании его природы и связанных с ним рисков, считает Чистюхин: тогда она может занять определенное место в составе диверсифицированного портфеля.	https://www.vedomosti.ru/investments/articles/2026/10/08/1235486-v-tsb-prizvali-ne-schitat-kriptovalyutu-zolotim-biletom	\N	2026-10-08 06:42:05+00	171
2	«Не надо жадничать». Главное из выступления Германа Грефа	8 октября председатель правления Сбербанка Герман Греф выступил на форуме «Настоящее – будущее», организованном «Сберинвестициями» в Москве. В программе форума четыре трека – визионерский, прикладной, трибуна эмитентов и молодежный. Глава кредитной организации открыл событие и рассказал на визионерском треке об изменении портрета инвестора, оценил риски при покупке биткойна и раскрыл, кто является «царем» на фондовом рынке.	https://www.vedomosti.ru/finance/articles/2026/10/08/1235376-glavnoe-vistupleniya-grefa	\N	2026-10-08 03:29:25+00	172
2	Лидер Партии пенсионеров стал депутатом заксобрания Карелии	Председатель Российской партии пенсионеров за социальную справедливость (РППСС) Эрик Праздников стал депутатом заксобрания Карелии и принял участие в первом заседании парламента восьмого созыва 5 октября, обратили внимание «Ведомости». Он намерен участвовать в реализации партийной программы «нормальной жизни», в центре которой человек и его интересы, на территории республики и надеется быть ей полезным, сказал политик «Ведомостям».	https://www.vedomosti.ru/politics/articles/2026/10/08/1235297-lider-partii-pensionerov	\N	2026-10-08 00:03:00+00	173
2	Что известно об атаке БПЛА на дата-центр «Яндекса» в Сасово	В дата-центре «Яндекса» в Сасове Рязанской области в результате атаки беспилотников произошел пожар, затронувший часть инфраструктуры. Работа площадки полностью остановлена, пострадавших нет.	https://www.vedomosti.ru/technology/articles/2026/10/08/1235289-chto-izvestno	\N	2026-10-07 23:37:48+00	174
2	Утренний звон по рынку акций 8 октября	Российский рынок акций в четверг открылся снижением. По состоянию на 09:15 мск индекс Мосбиржи опустился по отношению к закрытию предыдущего дня на 0,37% и составил 2328,74. Индекс РТС снизился на 0,37% и составил 858,21.	https://www.vedomosti.ru/investments/articles/2026/10/08/1235282-utrennii-zvon	\N	2026-10-07 23:20:23+00	175
2	Что значат вспышки слухов о чуме в Иркутской области	Роспотребнадзор завершает комплекс профилактических мероприятий в Иркутской области, Иркутске и Шелехове после смерти сотрудницы Иркутского научно-исследовательского противочумного института Сибири и Дальнего Востока. Об этом сообщила пресс-служба ведомства 7 октября. По данным на этот день, медицинское наблюдение завершено более чем за 90% контактных лиц. Нарушений состояния здоровья, связанных с инфекционными заболеваниями, у них не выявлено, отмечается в сообщении.	https://www.vedomosti.ru/society/articles/2026/10/08/1235223-chto-znachat-vspishki-sluhov-o-chume	\N	2026-10-07 14:12:48+00	176
2	Как молодежь вовлекают в гражданские сферы пилотирования дронов	В московском здании движения «Народный фронт» представили федеральную инициативу для подготовки пилотов БПЛА. Речь о проекте «На высоте!», задача которого – популяризировать профессию пилота современного типа. Как заявил на открытии вице-премьер правительства Дмитрий Чернышенко, сейчас в российских колледжах действует 40 специализированных БПЛА-классов.	https://www.vedomosti.ru/society/articles/2026/10/08/1235234-kak-molodezh-vovlekayut-v-grazhdanskie-sferi-pilotirovaniya-dronov	\N	2026-10-07 14:12:05+00	177
2	Регионы меняют спикеров заксобраний после выборов	В большей части регионов, где в единый день голосования 20 сентября параллельно с думскими прошли выборы депутатов заксобраний (таких субъектов Федерации было 39), состоялись первые заседания, на которых было избрано руководство. На данный момент свои посты сохранили председатели 19 региональных парламентов.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235232-regioni-menyayut-spikerov-zaksobranii	\N	2026-10-07 14:11:29+00	178
2	Сумма штрафов за незаконный наем иностранцев в РФ достигла 3,3 млрд рублей	В 2025 г. российские суды наложили штрафы на сумму 3,3 млрд руб. за незаконное привлечение иностранцев к работе, нарушение правил их занятости на торговых объектах и несоблюдение ограничений по отдельным видам деятельности. Данные приводятся в статистике судебного департамента при Верховном суде, с которой ознакомились «Ведомости». Речь идет о штрафах по ст. 18.15–18.17 Кодекса об административных правонарушениях (КоАП).	https://www.vedomosti.ru/society/articles/2026/10/08/1235231-summa-shtrafov-za-nezakonnii-naem-inostrantsev	\N	2026-10-07 14:10:51+00	179
2	Цифровые ограничения не помешали конкуренции партий в интернете	В Центральную избирательную комиссию (ЦИК) и комиссии субъектов на выборах в Госдуму 2026 г. поступило порядка 21 000 агитационных материалов тиражом 238 млн экземпляров: 3465 – это аудиовизуальные агитационно-пропагандистские материалы (АПМ) и лишь 681 – печатные, иные агитационные материалы – 176. «Ведомости» изучили эти данные.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235229-tsifrovie-ogranicheniya-ne-pomeshali-konkurentsii-partii	\N	2026-10-07 14:10:24+00	180
2	В НИУ ВШЭ указали на риски влияния цифровых платформ на экономику	Ученые НИУ ВШЭ оценили экономический эффект, который создают платформы, и указали в том числе на его негативные стороны и ограничения. Авторы обращают внимание на двойственность платформизации: механизмы повышения эффективности одновременно создают и риски, говорится в докладе «Цифровые платформы в России. Состояние, экономические эффекты и перспективы развития», с которым ознакомились «Ведомости».	https://www.vedomosti.ru/economics/articles/2026/10/08/1235246-riski-vliyaniya-tsifrovih-platform-na-ekonomiku	\N	2026-10-07 14:09:31+00	181
2	ОСАГО покрывает около 70% автомобилей такси	Страховой защитой сейчас охвачено 70% машин с разрешением на работу в такси, при этом рынок ОСАГО смещается в сторону краткосрочных договоров. Запуск проверки наличия полисов с помощью камер фото- и видеофиксации позволит снизить число незастрахованных автомобилей, считают эксперты	https://www.vedomosti.ru/finance/articles/2026/10/08/1235213-osago-pokrivaet-okolo-70-avtomobilei-taksi	\N	2026-10-07 14:09:00+00	182
2	Компании стали реже передавать дела о нарушениях сотрудников в полицию	Российские организации стали вдвое реже передавать материалы внутренних расследований о нарушениях своих сотрудников в правоохранительные органы: так поступает 31% опрошенных аудиторско-консалтинговой компанией Kept против 69% в 2023 г. Прекращать трудовые отношения по соглашению сторон и взыскивать ущерб с провинившихся сотрудников в качестве меры наказания также стали заметно реже.	https://www.vedomosti.ru/economics/articles/2026/10/08/1235212-kompanii-stali-rezhe-peredavat-dela-o-narusheniyah	\N	2026-10-07 14:08:32+00	183
2	В деловых районах Москвы в ближайшие пять лет появится более 2 млн кв. м офисов	40% из заявленных к вводу до конца 2030 г. офисных площадей (2,08 млн из 5,2 млн кв. м) появится в формирующихся деловых районах Москвы. Об этом говорится в исследовании консалтинговой компании Commonwealth Partnership (CMWP). В отчете девелопера Stone уточняется, что 1,52 млн кв. м будут возведены в пяти перспективных кластерах («Савеловская», «Кутузовский», «Калужская», «Ходынка» и «Силикатные – Магистральные улицы»), еще 564 000 кв. м сдадут в районах так называемой «новой волны» – Мневниках и на бывшей территории «Южный порт».	https://www.vedomosti.ru/realty/articles/2026/10/08/1235243-v-delovih-raionah-moskvi-poyavitsya	\N	2026-10-07 14:07:47+00	184
2	Производители дронов пожаловались на отказы в согласовании их полетов	Эксплуатанты беспилотных авиационных систем (БАС) с 29 сентября при подаче плана полета в систему организации воздушного движения получают отказы на использование воздушного пространства, если беспилотник не зарегистрирован в «ЭРА-Глонасс». Об этом говорится в письме ассоциации «Аэронекст» в Минтранс, Минпромторг и Генпрокуратуру от 6 октября. «Ведомости» ознакомились с документом. Его подлинность подтвердил представитель ассоциации.	https://www.vedomosti.ru/business/articles/2026/10/08/1235242-proizvoditeli-dronov-pozhalovalos-na-otkazi	\N	2026-10-07 14:05:49+00	185
2	Крупный бизнес может удвоить траты на нейросети	В 2026 г. расходы крупного российского бизнеса на использование нейросетей могут достичь 237 млрд руб. Такие расчеты содержатся в исследовании Orion soft, с которым ознакомились «Ведомости».	https://www.vedomosti.ru/technology/articles/2026/10/08/1235233-krupnii-biznes-mozhet-udvoit-trati-na-neiroseti	\N	2026-10-07 14:05:13+00	186
2	«Согаз» и «Ингосстрах» подали иски к «Книжному лабиринту» на 123 млн рублей	Страховые компании «Согаз» и «Ингосстрах» подали в Арбитражный суд Москвы иски к ООО «Книжный лабиринт» (юрлицо одноименной книжной сети; входит в холдинг «Лабиринт») на 110 млн руб. и 12,9 млн руб. соответственно. Это следует из картотеки арбитражных дел. Оба дела назначены к судебному разбирательству, но решения по ним пока не вынесены. Вторым ответчиком по иску «Ингосстраха» выступает ООО «Астор» – юрлицо торгового центра «Галерея «Астор» в Ростове-на-Дону.	https://www.vedomosti.ru/media/articles/2026/10/08/1235230-sogaz-ingosstrah-podali-iski-k-knizhnomu-labirintu	\N	2026-10-07 14:04:40+00	187
2	Flowwow создаст сеть вендинговых аппаратов по продаже цветов	Сервис Flowwow запускает новое направление: он планирует продавать цветы через вендинговые аппараты. По крайней мере компания начала искать сотрудников для развития данного сегмента, следует из информации, которая была опубликована на сайте hh.ru в начале октября. Впрочем, после запроса «Ведомостей» в компанию она была удалена. В описании к заявке говорилось, что новый «проект находится на этапе формирования устойчивой операционной модели и подготовки к дальнейшему масштабированию». О начале работы «флауматов» сервис сообщил также в своем Telegram-канале для курьеров.	https://www.vedomosti.ru/business/articles/2026/10/08/1235228-flowwow-sozdast-set-vendingovih-apparatov	\N	2026-10-07 14:04:15+00	188
2	Партия президента Турции укрепляется за счет видных оппозиционеров	Некогда оппозиционный мэр третьего по величине города Турции Измира Джемиль Тугай 7 октября присоединился к правящей Партии справедливости и развития (ПСР) президента Реджепа Эрдогана. До сих пор в турецкой прессе Измир именовали «цитаделью кемалистов» (сторонников светского пути развития основателя Турецкой Республики Мустафы Кемаля), поскольку с момента прихода ПСР к власти в стране в 2002 г. члены этой партии ни разу не побеждали на местных выборах в городе. До того как присоединиться к последним, Тугай состоял в кемалистской Народно-республиканской партии (НРП) и вышел из нее в июне текущего года во время партийного кризиса, который привел к расколу оппозиции и выходу из партии ее председателя Озгюря Озеля и других влиятельных политиков.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235216-partiya-prezidenta-turtsii-ukreplyaetsya	\N	2026-10-07 14:03:35+00	189
2	ЕС согласовал очередной пакет антироссийских санкций	Европейский союз (ЕС) принял очередной, уже 22-й пакет санкций против России. Его 7 октября одобрили послы стран ЕС. В скором времени пакет также должен быть одобрен Советом ЕС и вступить в силу. На этот раз в пакете оказалось более 1500 предприятий и физических лиц, в основном связанных с оборонной отраслью России, а также с производством товаров двойного назначения. Перечисленным лицам запретят въезд в ЕС, а все их активы на территории блока будут заморожены.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235214-es-soglasoval-ocherednoi-paket-sanktsii	\N	2026-10-07 14:03:13+00	190
2	Мост между Китаем и КНДР откроется после 12-летнего простоя	Новый автомобильный мост между китайским городом Даньдун и северокорейским Синыйджу через реку Ялуцзян (корейское название – Амноккан), строительство которого де-факто было завершено еще в 2014 г., может в ближайшем будущем быть введен в эксплуатацию. С конца сентября вокруг него, согласно южнокорейским СМИ со ссылкой на очевидцев, заметны действия, похожие на приготовления к открытию. Издание The Chosun Ilbo пишет о таких планах двух стран весьма уверенно.	https://www.vedomosti.ru/politics/articles/2026/10/08/1235210-most-mezhdu-kitaem-kndr-otkroetsya	\N	2026-10-07 14:02:53+00	191
2	Системы накопления безопасности	Президент Владимир Путин 6 октября провел большое совещание по развитию в России систем накопления энергии (СНЭ). На первый взгляд это не самая очевидная отраслевая тема для повестки президента, даже несмотря на значимый повод – ввод в эксплуатацию в Москве комплекса («гигафабрики») «Росатома» по производству электрических батарей. Отсутствие ярких заявлений в открытой части дополнительно подогревало интерес к закрытой части совещания.	https://www.vedomosti.ru/opinion/columns/2026/10/08/1235227-sistemi-nakopleniya-bezopasnosti	\N	2026-10-07 14:01:57+00	192
2	Планка вместо списка	Вице-премьер Дмитрий Григоренко в конце сентября назвал две цифры и один принцип: больше половины российских пользователей ИИ уже работают на отечественных моделях, по отдельным направлениям эти модели выигрывают у иностранных, а рынок остается открытым, потому что конкуренция повышает качество. Спорить с этим трудно. 6 октября на форуме «Цифровые решения» премьер Михаил Мишустин задал рамку: для критической инфраструктуры и чувствительных сфер правительство определит, когда допустимы только суверенные или национальные модели, а бизнесу дадут переходный период. Проект, который обсуждается параллельно, идет дальше этой рамки.	https://www.vedomosti.ru/opinion/columns/2026/10/08/1235224-planka-vmesto-spiska	\N	2026-10-07 14:01:33+00	193
2	Риск не принес доходности пайщикам	Пайщики фондов акций – биржевых и открытых – за три года не получили премии за риск, их абсолютная доходность составила всего 6,76%. К такому выводу пришло «Эксперт РА» в новом обзоре: агентство оценило результаты фондов с июня 2023 по май 2026 г. Риск окупился только в фондах драгоценных металлов. Их доходность составила 26,9% годовых, а максимальная просадка длилась всего три месяца.	https://www.vedomosti.ru/investments/articles/2026/10/08/1235226-risk-ne-prines-dohodnosti-paischikam	\N	2026-10-07 14:00:00+00	194
2	Итоги торгов на Мосбирже 7 октября	Главный бенчмарк российского фондового рынка по итогам основной сессии в среду, 7 октября, вырос на 0,38% до 2337,4 пункта. Его долларовый аналог индекс РТС прибавил 0,65% и составил 861,4 пункта.	https://www.vedomosti.ru/investments/articles/2026/10/07/1235215-itogi-torgov	\N	2026-10-07 12:36:34+00	195
2	Аудитор, сенатор, губернатор и глава Росреестра: чем известен Игорь Васильев	7 октября Хамовнический райсуд Москвы назначил домашний арест директору ФГАУ «Центральный парк «Патриот» Игорю Васильеву по делу о получении взятки в особо крупном размере (ч. 6 ст. 290 УК). По данным ТАСС, речь идет о 18 млн руб. Ранее под стражу были взяты два заместителя Васильева. Что известно о руководителе «Патриота» – в справке «Ведомостей».	https://www.vedomosti.ru/spravka/igor-vasilev	\N	2026-10-07 10:36:05+00	196
2	«Росатом» выкупил у Шишкарева 51% группы «Дело»	Госкорпорация «Росатом» выкупила у бизнесмена Сергея Шишкарева его долю в размере 51% в группе компаний «Дело». Об этом сообщил гендиректор «Росатома» Алексей Лихачев и подтвердил Шишкарев. Их заявления приводятся в сообщениях компаний 7 октября.	https://www.vedomosti.ru/business/articles/2026/10/07/1235090-rosatom-vikupil	\N	2026-10-07 06:17:04+00	197
3	«Яндекс» начал ограничивать работу своих сервисов после ударов БПЛА	«Яндекс» ограничил часть функций «Яндекс 360» – своего комплексного облачного сервиса, в который входят «Почта», «Мессенджер», «Диск» и многое другое. Это прямое следствие ударов БПЛА по его дата-центрам – менее чем за неделю они атаковали три ЦОДа «Яндекса» из пяти, вызвав перебои в работе экосистемы компании. Восстановление инфраструктуры может занять полгода.	https://www.cnews.ru/news/top/2026-10-12_yandeks_nachal_ogranichivat	\N	2026-10-12 04:08:00+00	198
3	Дешевой мобильной связи не останется. Виртуальных сотовых операторов отрегулируют, чтобы не демпинговали	В Минцифры идет обсуждение новых правил для виртуальных операторов связи. Оно крутится вокруг демпинга – тарифы у виртуальных операторов почти всегда ниже, нежели у федеральных. В Минцифры отмечают, что это выгодно населению, но бьет по крупным операторам – они теряют доходы. При этом «большая четверка» регулярно повышает собственные тарифы, заставляя своих абонентов уходить к виртуальным операторам за более низкими ценами на связь.	https://www.cnews.ru/news/top/2026-10-12_deshevoj_mobilnoj_svyazi	\N	2026-10-12 02:24:00+00	199
3	Минцифры и Минобороны усилят защиту дата-центров после атак на «Яндекс»	Минцифры и Минобороны России ведут проработку мер, направленных на защиту центров обработки данных. В результате ударов беспилотников по дата-центрам «Яндекса» в Сасове, Калуге и Владимире произошли сбои в работе почти всех сервисов компании: «Яндекс Go», «Яндекс еду», «Яндекс пэй», «Яндекс музыку», «Кинопоиск» и Delivery Club. Эксперты назвали сами удары по дата-центрам попыткой навредить цифровому суверенитету России, а не только ИТ-инфраструктуре частной компании.	https://www.cnews.ru/news/top/2026-10-12_mintsifry_i_minoborony_usilyat	\N	2026-10-12 01:58:00+00	200
3	Разработчики Linux «Альт» проиграли. Их «Свободный офис» не признан российским	Арбитражный суд признал законным отказ Минцифры России во включении пакета «Свободный офис» от «Базальт СПО», российского разработчика ОС «Альт», в реестр российского программного обеспечения. Спор касался того, может ли продукт на базе зарубежных Open Source считаться российским. Это дело важно в ситуации, когда на вопрос, могут ли ИТ-разработчики, использующие свободные библиотеки и производные от иностранных ИТ-решений, получать налоговые льготы и участвовать в госзакупках, нет однозначного ответа, считают юристы.	https://www.cnews.ru/news/top/2026-10-12_mintsifry_vyigrala_sud_u_razrabotchika	\N	2026-10-12 01:15:00+00	201
3	В России эпидемия зараженных смартфонов. Мобильников с вирусами стало больше на треть	Всего за три месяца лета 2026 г. в России на треть выросло число жителей, в чьих смартфонах есть вредоносное ПО. Одна из причин – уровень работы системы блокировки мошеннических вызовов. Количество заблокированных подозрительных вызовов, напротив, столь же стремительно растет – например, в августе 2026 г. их стало на 75% меньше, чем годом ранее. Также зараженные смартфоны продаются прямо на маркетплейсах – вирусы в них вшивают на производстве.	https://www.cnews.ru/news/top/2026-10-12_v_rossii_epidemiya_zarazhennyh	\N	2026-10-12 00:10:00+00	202
3	Нанесен удар по третьему ЦОДу «Яндекса». Накануне компания сняла с себя ответственность перед пользователями при атаках БПЛА	БПЛА ударили по третьему дата-центру Яндекса, на этот раз во Владимире. Он полностью выведен из строя. Всего у «Яндекса» пять ЦОДов, три уже пострадали от налетов. «Яндекс» снял с себя всю ответственность перед клиентами за неработающие сервисы – соответствующий пункт добавлен в пользовательское соглашение сервисов «Яндекса».	https://www.cnews.ru/news/top/2026-10-11_tretij_tsod_yandeksa_pod	\N	2026-10-11 03:34:00+00	203
3	Программист в одиночку бросил вызов закрытому контуру. Он вносит в реестр ПО долговременную память для ИИ-агентов, которые будут работать без интернета	Российский программист Михаил Сингатуллин, имеющий за плечами 22 года опыта в системной интеграции, проектировании сетей связи и серверной архитектуры, подал заявку на включение в реестр российского ПО программного комплекса, который борется с «амнезией» у ИИ-агентов. Отсутствие памяти возникает в закрытых контурах и при ограничениях в интернете.	https://www.cnews.ru/news/top/2026-10-09_programmist_v_odinochku_brosil	\N	2026-10-09 07:11:00+00	204
3	Россию завалило крайне опасными смартфонами со встроенными вирусами. Они официально продаются в Ozon, Wildberries и «Яндекс Маркете»	В мире началось массовое распространение китайских недорогих смартфонов, в прошивку которых еще на этапе производства встраивается вредоносное ПО. Их можно купить и в России – у одного из брендов, Doogee, даже есть официальный российский онлайн-магазин. Устройства с сюрпризом в прошивке продаются на Ozon, Wildberries и «Яндекс Маркете».	https://www.cnews.ru/news/top/2026-10-09_rossiyu_zavalilo_krajne_opasnymi	\N	2026-10-09 06:05:00+00	205
3	Telegram для ПК позволяет желающим тайком воровать файлы	Исследователи безопасности BeakSec обнаружили опасную ИТ-уязвимость в Telegram для персональных компьютеров, которая позволяла злоумышленникам похищать файлы с компьютера незаметно для пользователя. В результате атакующий мог использовать специальный обработчик для отправки файлов с устройства без дополнительного подтверждения со стороны пользователя. Под угрозой могут оказаться не только файлы сессии Telegram, но и другие данные, доступные пользователю.	https://www.cnews.ru/news/top/2026-10-09_telegram_dlya_personalnyh_kompyuterov	\N	2026-10-09 05:26:00+00	207
3	Подтверждена технологическая совместимость DLP-системы Falcongaze SecureTower и межсетевого экрана Ideco NGFW Novum	Falcongaze и Ideco сообщили об успешном завершении испытаний на совместимость DLP-системы Falcongaze SecureTower и Ideco NGFW Novum — многофункционального...	https://www.cnews.ru/news/line/2026-10-09_podtverzhdena_tehnologicheskaya	\N	2026-10-09 04:11:00+00	208
3	США перекрыли дорогу высококлассным программистам в Microsoft и Adobe. Компании подозревают в мухлеже с визами	Власти США заморозили на неопределенный срок оформление грин-карт для работников Microsoft и Adobe с визами H-1B. Их открыто обвинили в мошенничестве с персоналом – они нанимали больше иностранцев, чем увольняли американцев. Также под подозрением ИТ-компании Cognizant, Infosys, Tata Consultancy, Wipro, HCL и Capgemini – их работникам грин-карты теперь тоже не выдают.	https://www.cnews.ru/news/top/2026-10-09_amerika_perekryla_dorogu	\N	2026-10-09 03:43:00+00	209
\.


--
-- Data for Name: signals; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.signals (cluster_id, category, headline, hotness, why_now, summary, draft, confidence_score, id, created_at) FROM stdin;
\.


--
-- Data for Name: signalsources; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.signalsources (signal_id, publication_id, id) FROM stdin;
\.


--
-- Data for Name: sources; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.sources (name, source_type, url, reliability_score, id, api_url) FROM stdin;
Коммерсантъ	RSS	https://www.kommersant.ru/	8.5	1	https://www.kommersant.ru/RSS/news.xml
Ведомости	RSS	https://www.vedomosti.ru/	8.5	2	https://www.vedomosti.ru/rss/articles
CNews	RSS	https://www.cnews.ru/	8	3	https://www.cnews.ru/inc/rss/news.xml
Лента.ру	RSS	https://lenta.ru/	7.5	4	https://lenta.ru/rss
РИА Новости (Экономика)	RSS	https://ria.ru/	8	5	https://ria.ru/export/rss2/economy/index.xml
\.


--
-- Data for Name: targetroles; Type: TABLE DATA; Schema: public; Owner: user
--

COPY public.targetroles (name, id) FROM stdin;
\.


--
-- Name: clusteritems_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.clusteritems_id_seq', 1, false);


--
-- Name: digests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.digests_id_seq', 1, false);


--
-- Name: digestsignals_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.digestsignals_id_seq', 1, false);


--
-- Name: publicationclusters_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.publicationclusters_id_seq', 1, false);


--
-- Name: rawpublications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.rawpublications_id_seq', 209, true);


--
-- Name: signals_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.signals_id_seq', 1, false);


--
-- Name: signalsources_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.signalsources_id_seq', 1, false);


--
-- Name: sources_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.sources_id_seq', 5, true);


--
-- Name: targetroles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: user
--

SELECT pg_catalog.setval('public.targetroles_id_seq', 1, false);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: clusteritems pk_clusteritems; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.clusteritems
    ADD CONSTRAINT pk_clusteritems PRIMARY KEY (id);


--
-- Name: digests pk_digests; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digests
    ADD CONSTRAINT pk_digests PRIMARY KEY (id);


--
-- Name: digestsignals pk_digestsignals; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digestsignals
    ADD CONSTRAINT pk_digestsignals PRIMARY KEY (id);


--
-- Name: publicationclusters pk_publicationclusters; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.publicationclusters
    ADD CONSTRAINT pk_publicationclusters PRIMARY KEY (id);


--
-- Name: rawpublications pk_rawpublications; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.rawpublications
    ADD CONSTRAINT pk_rawpublications PRIMARY KEY (id);


--
-- Name: signals pk_signals; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signals
    ADD CONSTRAINT pk_signals PRIMARY KEY (id);


--
-- Name: signalsources pk_signalsources; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signalsources
    ADD CONSTRAINT pk_signalsources PRIMARY KEY (id);


--
-- Name: sources pk_sources; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.sources
    ADD CONSTRAINT pk_sources PRIMARY KEY (id);


--
-- Name: targetroles pk_targetroles; Type: CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.targetroles
    ADD CONSTRAINT pk_targetroles PRIMARY KEY (id);


--
-- Name: clusteritems fk_clusteritems_cluster_id_publicationclusters; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.clusteritems
    ADD CONSTRAINT fk_clusteritems_cluster_id_publicationclusters FOREIGN KEY (cluster_id) REFERENCES public.publicationclusters(id) ON DELETE CASCADE;


--
-- Name: clusteritems fk_clusteritems_publication_id_rawpublications; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.clusteritems
    ADD CONSTRAINT fk_clusteritems_publication_id_rawpublications FOREIGN KEY (publication_id) REFERENCES public.rawpublications(id) ON DELETE CASCADE;


--
-- Name: digests fk_digests_target_role_id_targetroles; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digests
    ADD CONSTRAINT fk_digests_target_role_id_targetroles FOREIGN KEY (target_role_id) REFERENCES public.targetroles(id) ON DELETE SET NULL;


--
-- Name: digestsignals fk_digestsignals_digest_id_digests; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digestsignals
    ADD CONSTRAINT fk_digestsignals_digest_id_digests FOREIGN KEY (digest_id) REFERENCES public.digests(id) ON DELETE CASCADE;


--
-- Name: digestsignals fk_digestsignals_signal_id_signals; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.digestsignals
    ADD CONSTRAINT fk_digestsignals_signal_id_signals FOREIGN KEY (signal_id) REFERENCES public.signals(id) ON DELETE CASCADE;


--
-- Name: publicationclusters fk_publicationclusters_primary_publication_id_rawpublications; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.publicationclusters
    ADD CONSTRAINT fk_publicationclusters_primary_publication_id_rawpublications FOREIGN KEY (primary_publication_id) REFERENCES public.rawpublications(id) ON DELETE CASCADE;


--
-- Name: rawpublications fk_rawpublications_source_id_sources; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.rawpublications
    ADD CONSTRAINT fk_rawpublications_source_id_sources FOREIGN KEY (source_id) REFERENCES public.sources(id) ON DELETE SET NULL;


--
-- Name: signals fk_signals_cluster_id_publicationclusters; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signals
    ADD CONSTRAINT fk_signals_cluster_id_publicationclusters FOREIGN KEY (cluster_id) REFERENCES public.publicationclusters(id) ON DELETE CASCADE;


--
-- Name: signalsources fk_signalsources_publication_id_rawpublications; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signalsources
    ADD CONSTRAINT fk_signalsources_publication_id_rawpublications FOREIGN KEY (publication_id) REFERENCES public.rawpublications(id) ON DELETE CASCADE;


--
-- Name: signalsources fk_signalsources_signal_id_signals; Type: FK CONSTRAINT; Schema: public; Owner: user
--

ALTER TABLE ONLY public.signalsources
    ADD CONSTRAINT fk_signalsources_signal_id_signals FOREIGN KEY (signal_id) REFERENCES public.signals(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict lIVTUCpLbeeZsMbBDu8bqZOUP36WwVLCMT7IxYJGMzsQom4H4ngb6hXbDBg1ScL

