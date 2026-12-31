select user_id, data as data_pesagem, peso_kg
from {{ source('app', 'pesagens') }}
