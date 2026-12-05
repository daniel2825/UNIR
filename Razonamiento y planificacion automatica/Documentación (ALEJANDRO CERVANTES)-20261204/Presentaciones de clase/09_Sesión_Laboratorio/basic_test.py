import requests
import time
import pathlib
import argparse

def call_planner (domain_pddl, problem_pddl, planner_name='lama-first', 
                  base_url='https://solver.planning.domains:5001'):

    req_body = {
        "domain":domain_pddl,
        "problem":problem_pddl
    }

    # Send job request to solve endpoint
    solve_request_url=requests.post(f"{base_url}/package/{planner_name}/solve", json=req_body).json()

    # Query the result in the job
    celery_result=requests.post(f'{base_url}' + solve_request_url['result'])

    print('Computing...')
    while celery_result.json().get("status","")== 'PENDING':

        # Query the result every 0.5 seconds while the job is executing
        celery_result=requests.post(f'{base_url}' + solve_request_url['result'])
        time.sleep(0.5)

    # pprint(celery_result.json())
    return celery_result.json()

# Load the 


'''
   Recursively find files (used for tests)
'''
def read_pddl_file (dir,filename,recursive=True):


    matching_files=[]
    # After unzipping, a preffix is added to the base name
    if recursive:
        for path in pathlib.Path(dir).rglob(f'*{filename}'):
            matching_files.append (path.absolute())
    else:
        for path in pathlib.Path(dir).glob(f'{filename}'):
            matching_files.append (path.absolute())

    # matching_files = list(glob.iglob(f'{dir}/*/{filename}', recursive=True))
    if len(matching_files)==1:
        first_file = matching_files[0]
        # full_filename = f'{os.getcwd()}/{first_file}
        full_filename=first_file
        # print (f'Opening  {full_filename} as {filename}')
        with open(full_filename, 'r') as file:
            text = file.read()
        return text
    else:
        print (f'Found none, or more than one file for {filename}: {matching_files}')
        return None
   
def run_basic (domaindir,domain_file='rovers_dominio.pddl',problem_file='rovers_problema.pddl'):
    print ("\n-------------------------------------------------------------------------")
    print (f'Carpeta:{domaindir} Dominio: {domain_file} Problema: {problem_file}')
    print ("-------------------------------------------------------------------------\n")


    domain_pddl = read_pddl_file (domaindir,domain_file)
    problem_pddl = read_pddl_file (domaindir,problem_file)

    # Ejemplo de llamada a lama-first
    result_lama=call_planner (domain_pddl,problem_pddl)
    print ("Plan=", result_lama['result']['output']['sas_plan'])
    i=result_lama['result']['stdout'].find('Total time')
    print ("STDOUT\n", result_lama['result']['stdout'][i:])

    # Ejemplo de llamada a bfws
    result_bfws=call_planner (domain_pddl,problem_pddl,planner_name='dual-bfws-ffparser')
    print ("Plan=", result_bfws['result']['output'])
    i=result_bfws['result']['stdout'].find('Total time')
    print ("STDOUT\n", result_bfws['result']['stdout'][i:])


def run_parte_2 (domaindir,domain_file='rovers_dominio.pddl'):
    problem_file='rovers_parte2.1_problema.pddl'
    run_basic(domaindir,domain_file,problem_file)
    problem_file='rovers_parte2.2_problema.pddl'
    run_basic(domaindir,domain_file,problem_file)


def run_parte_4 (domaindir):
    problem_file='rovers_parte4_problema.pddl'
    domain_file='rovers_parte4_dominio.pddl'
    run_basic(domaindir,domain_file,problem_file)



if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Ejecuta tests de la parte 1')
    parser.add_argument('--domaindir', metavar='domaindir', required=True,
                        help='Nombre de carpeta con dominio y problema')
    args = parser.parse_args()
    run_basic(domaindir = args.domaindir)
