from setuptools import setup
from os import path

DIR = path.dirname(path.abspath(__file__))
# INSTALL_PACKAGES = open(path.join(DIR, 'requirements.txt')).read().splitlines()

with open(path.join(DIR, 'README.md'),encoding='utf-8') as f:
    README = f.read()

setup(
    name='crown-iotdb-client',
    packages=['crown'],
    description="crown is a small ORM for Apache IoTDB's REST v2 API and Tree data model.",
    long_description=README,
    long_description_content_type='text/markdown',
    install_requires=[
        'requests>=2.23.0'
    ],
    version='0.3.1',
    url='https://github.com/iotdb-ecosystem/crown-iotdb-client',
    author='machine-w',
    author_email='steve2008.ma@gmail.com',
    keywords=['orm','iotdb','apache-iotdb','TSDB','Time Series Database','connector','python'],
    tests_require=[
        'pytest',
        'pytest-faker',
        'pytest-sugar',
        'numpy',
        'pandas'
    ],
    package_data={
        # include json and txt files
        '': ['*.rst','*.txt'],
    },
    include_package_data=True,
    python_requires='>=3'
)
