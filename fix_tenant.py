with open('openapi.yaml', 'r') as f:
    content = f.read()

import re
content = re.sub(r'(\n  /tenant/organization:\n    put:\n      tags:\n      - )Tenant', r'\1Tenant Management', content)
with open('openapi.yaml', 'w') as f:
    f.write(content)
