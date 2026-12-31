select user_id, g_por_kg
from {{ source('app', 'metas_alimentares') }}
