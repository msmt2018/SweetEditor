from .cpp import generate_cpp
from .java import generate_java

BACKENDS = {
    "cpp": generate_cpp,
    "java": generate_java,
}
